import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/services/firebase_service.dart';

/// Persistencia de proveedores y movimientos de saldo en Firestore.
class OperationalExpenseFirestoreService {
  /// Inyecta el acceso a Firestore y transacciones.
  OperationalExpenseFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  /// Crea un proveedor para [userId] y retorna su id.
  ///
  /// Si [initialBalanceCop] es mayor que cero registra, en la misma transacción, un
  /// movimiento inicial `new_debt` con [initialNote] obligatorio.
  Future<String> createSupplier({
    required String userId,
    required String name,
    String phone = '',
    int initialBalanceCop = 0,
    String initialNote = '',
  }) async {
    try {
      final trimmedName = name.trim();
      if (trimmedName.isEmpty) {
        throw const ValidationFailure(
          'El nombre del proveedor es obligatorio.',
        );
      }
      if (initialBalanceCop < 0) {
        throw const ValidationFailure(
          'El saldo inicial no puede ser negativo.',
        );
      }
      if (initialBalanceCop > 0 && initialNote.trim().isEmpty) {
        throw const ValidationFailure(
          'La nota es obligatoria cuando agregas un saldo inicial.',
        );
      }

      return _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final supplierRef = fs.collection(collectionNameSuppliers).doc();
        transaction.set(supplierRef, {
          'id': supplierRef.id,
          'user_id': userId,
          'name': trimmedName,
          'phone': phone.trim(),
          'outstanding_balance_cop': initialBalanceCop,
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });

        if (initialBalanceCop > 0) {
          final movementRef = supplierRef
              .collection(collectionNameSupplierBalanceMovements)
              .doc();
          transaction.set(movementRef, {
            'id': movementRef.id,
            'user_id': userId,
            'supplier_id': supplierRef.id,
            'supplier_name': trimmedName,
            'movement_type': SupplierMovementType.newDebt.value,
            'amount_cop': initialBalanceCop,
            'note': initialNote.trim(),
            'balance_before_cop': 0,
            'balance_after_cop': initialBalanceCop,
            'movement_date': Timestamp.fromDate(DateTime.now()),
            'created_at': FieldValue.serverTimestamp(),
          });
        }

        return supplierRef.id;
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Registra un movimiento de saldo sobre un proveedor en una transacción.
  ///
  /// Reglas:
  /// - [SupplierMovementType.newDebt] incrementa saldo pendiente.
  /// - [SupplierMovementType.payment] decrementa saldo pendiente y no permite saldo negativo.
  /// - [RegisterSupplierMovementParams.note] es obligatoria.
  Future<void> registerSupplierMovement({
    required String userId,
    required RegisterSupplierMovementParams params,
  }) async {
    try {
      if (params.amountCop <= 0) {
        throw const ValidationFailure('El valor debe ser mayor que cero.');
      }
      if (params.note.trim().isEmpty) {
        throw const ValidationFailure(
          'Debes escribir una nota para registrar el movimiento.',
        );
      }

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final supplierRef = fs
            .collection(collectionNameSuppliers)
            .doc(params.supplierId.trim());
        final supplierSnap = await transaction.get(supplierRef);
        if (!supplierSnap.exists || supplierSnap.data() == null) {
          throw const ValidationFailure('Proveedor no encontrado.');
        }
        final supplierData = supplierSnap.data()!;
        if ((supplierData['user_id'] as String?) != userId) {
          throw const ValidationFailure(
            'No tienes permisos para este proveedor.',
          );
        }

        final supplierName = (supplierData['name'] as String?) ?? '';
        final before =
            (supplierData['outstanding_balance_cop'] as num?)?.toInt() ?? 0;
        final isPayment = params.movementType == SupplierMovementType.payment;
        final after = isPayment
            ? before - params.amountCop
            : before + params.amountCop;
        if (after < 0) {
          throw const ValidationFailure(
            'El abono supera el saldo pendiente del proveedor.',
          );
        }

        final movementRef = supplierRef
            .collection(collectionNameSupplierBalanceMovements)
            .doc();
        transaction.set(movementRef, {
          'id': movementRef.id,
          'user_id': userId,
          'supplier_id': supplierRef.id,
          'supplier_name': supplierName,
          'movement_type': params.movementType.value,
          'amount_cop': params.amountCop,
          'note': params.note.trim(),
          'balance_before_cop': before,
          'balance_after_cop': after,
          'movement_date': Timestamp.fromDate(params.movementDate),
          'created_at': FieldValue.serverTimestamp(),
        });

        transaction.update(supplierRef, {
          'outstanding_balance_cop': after,
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Stream de proveedores del usuario para el listado principal.
  Stream<List<Map<String, dynamic>>> watchSuppliers(String userId) {
    return _firebaseService.firestore
        .collection(collectionNameSuppliers)
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return <String, dynamic>{...data, 'id': doc.id};
          }).toList(),
        );
  }

  /// Lee un proveedor por [supplierId].
  Future<Map<String, dynamic>?> getSupplier(String supplierId) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameSuppliers)
          .doc(supplierId)
          .get();
      if (!snap.exists) return null;
      return <String, dynamic>{...snap.data()!, 'id': snap.id};
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lista movimientos de un proveedor filtrando por tipo y rango.
  Future<List<Map<String, dynamic>>> getSupplierMovements({
    required String supplierId,
    required SupplierMovementType movementType,
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameSuppliers)
          .doc(supplierId)
          .collection(collectionNameSupplierBalanceMovements)
          .where('movement_type', isEqualTo: movementType.value)
          .where(
            'movement_date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startInclusive),
          )
          .where('movement_date', isLessThan: Timestamp.fromDate(endExclusive))
          .orderBy('movement_date', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
