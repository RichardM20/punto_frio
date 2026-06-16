import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Acceso a la colección [collectionNameCashShifts] (turnos de caja).
class CashShiftFirestoreService {
  CashShiftFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  static void _assertOwnedByUser(Map<String, dynamic> data, String userId) {
    final owner = data['user_id'] as String?;
    if (owner != null && owner.isNotEmpty && owner != userId) {
      throw const ValidationFailure('Este turno pertenece a otro usuario.');
    }
  }

  static void _assertAccountOwnedByUser(
    Map<String, dynamic> data,
    String userId,
  ) {
    final owner = data['user_id'] as String?;
    if (owner != null && owner.isNotEmpty && owner != userId) {
      throw const ValidationFailure('Esta cuenta pertenece a otro usuario.');
    }
  }

  /// Stream del turno `open` del negocio, o `null` si no hay ninguno.
  Stream<Map<String, dynamic>?> watchOpenShiftMap(String userId) {
    return _firebaseService.firestore
        .collection(collectionNameCashShifts)
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: CashShiftStatus.open.value)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          final doc = snapshot.docs.first;
          return <String, dynamic>{...doc.data(), 'id': doc.id};
        });
  }

  /// Historial de turnos cerrados, más recientes primero.
  Stream<List<Map<String, dynamic>>> watchClosedShiftMaps(
    String userId, {
    int limit = 50,
  }) {
    return _firebaseService.firestore
        .collection(collectionNameCashShifts)
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: CashShiftStatus.closed.value)
        .orderBy('opened_at', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
              .toList(),
        );
  }

  /// Abre un turno si no existe otro `open` para el mismo [userId].
  ///
  /// Retorna el id del documento creado.
  Future<String> openShift(OpenCashShiftParams params) async {
    final userId = params.userId.trim();
    if (userId.isEmpty) {
      throw const ValidationFailure('Usuario de negocio no válido.');
    }
    if (params.mainAccountId.trim().isEmpty) {
      throw const ValidationFailure('Indica la cuenta caja mayor del turno.');
    }
    if (params.openingBalances.isEmpty) {
      throw const ValidationFailure(
        'Indica al menos un saldo de apertura por cuenta.',
      );
    }

    try {
      return await _firebaseService.runTransaction((transaction) async {
        final openQuery = _firebaseService.firestore
            .collection(collectionNameCashShifts)
            .where('user_id', isEqualTo: userId)
            .where('status', isEqualTo: CashShiftStatus.open.value)
            .limit(1);
        final openSnap = await openQuery.get();
        if (openSnap.docs.isNotEmpty) {
          throw const ValidationFailure(
            'Ya hay un turno de caja abierto. Ciérralo antes de abrir otro.',
          );
        }

        final mainRef = _firebaseService.firestore
            .collection(collectionNameFinancialAccounts)
            .doc(params.mainAccountId);
        final mainSnap = await transaction.get(mainRef);
        if (!mainSnap.exists) {
          throw const ValidationFailure('La caja mayor no existe.');
        }
        final mainData = mainSnap.data()!;
        _assertAccountOwnedByUser(mainData, userId);
        if (mainData['is_active'] != true) {
          throw const ValidationFailure('La caja mayor no está activa.');
        }
        if (mainData['is_caja_mayor'] != true) {
          throw const ValidationFailure(
            'La cuenta indicada no está designada como caja mayor.',
          );
        }

        for (final entry in params.openingBalances.entries) {
          if (entry.value < 0) {
            throw const ValidationFailure(
              'Los saldos de apertura no pueden ser negativos.',
            );
          }
        }

        final shiftRef = _firebaseService.firestore
            .collection(collectionNameCashShifts)
            .doc();
        transaction.set(shiftRef, {
          'user_id': userId,
          'status': CashShiftStatus.open.value,
          'opened_by': params.openedBy.trim(),
          'opened_by_name': params.openedByName.trim(),
          'opened_at': FieldValue.serverTimestamp(),
          'main_account_id': params.mainAccountId.trim(),
          'opening_balances': params.openingBalances,
          'expected_closing': <String, int>{},
          'counted_closing': <String, int>{},
          'variances': <String, int>{},
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });
        return shiftRef.id;
      });
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Cierra un turno `open`, persistiendo arqueo y diferencias.
  Future<void> closeShift(CloseCashShiftParams params) async {
    final userId = params.userId.trim();
    final shiftId = params.shiftId.trim();
    if (userId.isEmpty || shiftId.isEmpty) {
      throw const ValidationFailure('Turno o usuario no válido.');
    }
    if (params.countedClosing.isEmpty) {
      throw const ValidationFailure(
        'Indica el efectivo contado por cuenta.',
      );
    }

    try {
      await _firebaseService.runTransaction((transaction) async {
        final shiftRef = _firebaseService.firestore
            .collection(collectionNameCashShifts)
            .doc(shiftId);
        final shiftSnap = await transaction.get(shiftRef);
        if (!shiftSnap.exists) {
          throw const ValidationFailure('El turno no existe.');
        }
        final data = shiftSnap.data()!;
        _assertOwnedByUser(data, userId);
        if (data['status'] != CashShiftStatus.open.value) {
          throw const ValidationFailure('El turno ya está cerrado.');
        }

        final openingBalances = CashShiftModel.copMapFromFirestore(
          data['opening_balances'],
        );
        final expectedClosing = params.expectedClosing.isNotEmpty
            ? Map<String, int>.from(params.expectedClosing)
            : computeCashShiftExpectedClosing(
                openingBalances: openingBalances,
              );
        final variances = computeCashShiftVariances(
          expectedClosing: expectedClosing,
          countedClosing: params.countedClosing,
        );
        if (cashShiftVariancesRequireNotes(variances)) {
          final note = params.notes?.trim() ?? '';
          if (note.isEmpty) {
            throw const ValidationFailure(
              'Indica una nota explicando la diferencia de caja.',
            );
          }
        }

        for (final entry in params.countedClosing.entries) {
          if (entry.value < 0) {
            throw const ValidationFailure(
              'El efectivo contado no puede ser negativo.',
            );
          }
        }

        transaction.update(shiftRef, {
          'status': CashShiftStatus.closed.value,
          'closed_at': FieldValue.serverTimestamp(),
          'closed_by': params.closedBy.trim(),
          'closed_by_name': params.closedByName.trim(),
          'expected_closing': expectedClosing,
          'counted_closing': params.countedClosing,
          'variances': variances,
          'notes': params.notes?.trim(),
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
