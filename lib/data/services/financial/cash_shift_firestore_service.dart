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
  /// Modelo nuevo: [OpenCashShiftParams.operatingOpenings] transfiere fondo
  /// caja mayor → menores en la misma transacción. Legacy: solo [openingBalances].
  Future<String> openShift(OpenCashShiftParams params) async {
    final userId = params.userId.trim();
    if (userId.isEmpty) {
      throw const ValidationFailure('Usuario de negocio no válido.');
    }
    if (params.mainAccountId.trim().isEmpty) {
      throw const ValidationFailure('Indica la cuenta caja mayor del turno.');
    }
    if (!params.usesOperatingModel && params.openingBalances.isEmpty) {
      throw const ValidationFailure(
        'Indica al menos un saldo de apertura por cuenta.',
      );
    }

    final shiftsCol = _firebaseService.firestore.collection(
      collectionNameCashShifts,
    );
    final openQuery = shiftsCol
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: CashShiftStatus.open.value)
        .limit(1);
    final openSnap = await openQuery.get();
    if (openSnap.docs.isNotEmpty) {
      throw const ValidationFailure(
        'Ya hay un turno de caja abierto. Ciérralo antes de abrir otro.',
      );
    }

    // Índice existente: user_id + status + opened_at (no requiere índice por closed_at).
    // Las consultas van fuera de la transacción: en web no se puede usar Query.get()
    // dentro de runTransaction (solo transaction.get(DocumentReference)).
    final closedQuery = shiftsCol
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: CashShiftStatus.closed.value)
        .orderBy('opened_at', descending: true)
        .limit(50);
    final closedSnap = await closedQuery.get();
    final lastClosed = _lastClosedShiftTimesFromDocs(closedSnap.docs);
    final openBlocked = cashShiftOpenBlockedMessage(
      lastClosedAt: lastClosed.lastClosedAt,
      lastClosedShiftOpenedAt: lastClosed.lastOpenedAt,
    );
    if (openBlocked != null) {
      throw ValidationFailure(openBlocked);
    }

    try {
      return await _firebaseService.runTransaction((transaction) async {
        final accountsCol = _firebaseService.firestore.collection(
          collectionNameFinancialAccounts,
        );
        final mainRef = accountsCol.doc(params.mainAccountId);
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
        final mainName = (mainData['name'] as String?)?.trim() ?? '';

        final performedBy = params.openedByName.trim().isEmpty
            ? 'Operador'
            : params.openedByName.trim();
        if (performedBy.length > kBalanceTransferPerformedByNameMaxLength) {
          throw ValidationFailure(
            'El nombre no puede superar $kBalanceTransferPerformedByNameMaxLength caracteres.',
          );
        }

        Map<String, int> openingBalancesToStore;
        Map<String, int> operatingOpeningsToStore = const {};
        String? bankId;
        int? bankOpening;
        final minorTransfers = <({String id, String name, int amount})>[];

        if (params.usesOperatingModel) {
          operatingOpeningsToStore = {
            for (final entry in params.operatingOpenings.entries)
              if (entry.value > 0) entry.key: entry.value,
          };
          if (operatingOpeningsToStore.isEmpty) {
            throw const ValidationFailure(
              'Indica el fondo a transferir a al menos una caja menor.',
            );
          }

          final transferTotal = totalOperatingOpeningCop(
            operatingOpeningsToStore,
          );
          final mainBalance =
              (mainData['current_balance'] as num?)?.toInt() ?? 0;
          if (mainBalance < transferTotal) {
            throw const ValidationFailure(
              'Saldo insuficiente en caja mayor para el fondo de apertura.',
            );
          }

          for (final entry in operatingOpeningsToStore.entries) {
            if (entry.key == params.mainAccountId) {
              throw const ValidationFailure(
                'La caja mayor no puede ser caja menor operativa.',
              );
            }
            final minorRef = accountsCol.doc(entry.key);
            final minorSnap = await transaction.get(minorRef);
            if (!minorSnap.exists) {
              throw const ValidationFailure('Una caja menor no existe.');
            }
            final minorData = minorSnap.data()!;
            _assertAccountOwnedByUser(minorData, userId);
            if (minorData['is_active'] != true) {
              throw const ValidationFailure(
                'Una caja menor seleccionada no está activa.',
              );
            }
            if (minorData['account_type'] != AccountType.cash.value) {
              throw const ValidationFailure(
                'Solo cuentas de efectivo pueden ser cajas menores.',
              );
            }
            if (minorData['is_caja_mayor'] == true) {
              throw const ValidationFailure(
                'La caja mayor no puede recibir fondo operativo.',
              );
            }
            minorTransfers.add((
              id: entry.key,
              name: (minorData['name'] as String?)?.trim() ?? '',
              amount: entry.value,
            ));
          }

          bankId = params.bankOperatingAccountId?.trim();
          bankOpening = params.bankOpeningBalanceCop;
          if (bankId != null && bankId.isNotEmpty) {
            if (bankOpening == null || bankOpening < 0) {
              throw const ValidationFailure(
                'Indica el saldo de apertura de la cuenta bancaria.',
              );
            }
            final bankRef = accountsCol.doc(bankId);
            final bankSnap = await transaction.get(bankRef);
            if (!bankSnap.exists) {
              throw const ValidationFailure('La cuenta bancaria no existe.');
            }
            final bankData = bankSnap.data()!;
            _assertAccountOwnedByUser(bankData, userId);
            if (bankData['is_active'] != true) {
              throw const ValidationFailure(
                'La cuenta bancaria no está activa.',
              );
            }
            if (bankData['account_type'] != AccountType.bank.value) {
              throw const ValidationFailure(
                'La cuenta seleccionada no es bancaria.',
              );
            }
          } else {
            bankId = null;
            bankOpening = null;
          }

          openingBalancesToStore = cashShiftLedgerOpeningBalances(
            openingBalances: const {},
            operatingOpenings: operatingOpeningsToStore,
            bankOperatingAccountId: bankId,
            bankOpeningBalanceCop: bankOpening,
          );
        } else {
          for (final entry in params.openingBalances.entries) {
            if (entry.value < 0) {
              throw const ValidationFailure(
                'Los saldos de apertura no pueden ser negativos.',
              );
            }
          }
          openingBalancesToStore = params.openingBalances;
        }

        final shiftRef = shiftsCol.doc();
        final shiftId = shiftRef.id;

        final shiftPayload = <String, dynamic>{
          'user_id': userId,
          'status': CashShiftStatus.open.value,
          'opened_by': params.openedBy.trim(),
          'opened_by_name': params.openedByName.trim(),
          'opened_at': FieldValue.serverTimestamp(),
          'main_account_id': params.mainAccountId.trim(),
          'opening_balances': openingBalancesToStore,
          'expected_closing': <String, int>{},
          'counted_closing': <String, int>{},
          'variances': <String, int>{},
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        };

        if (params.usesOperatingModel) {
          shiftPayload['operating_openings'] = operatingOpeningsToStore;
          if (bankId != null && bankOpening != null) {
            shiftPayload['bank_operating_account_id'] = bankId;
            shiftPayload['bank_opening_balance_cop'] = bankOpening;
          }
        }

        transaction.set(shiftRef, shiftPayload);

        if (params.usesOperatingModel) {
          final transfersCol = _firebaseService.firestore.collection(
            collectionNameBalanceTransfers,
          );
          for (final transfer in minorTransfers) {
            final minorRef = accountsCol.doc(transfer.id);
            transaction.update(mainRef, {
              'current_balance': FieldValue.increment(-transfer.amount),
              'updated_at': FieldValue.serverTimestamp(),
            });
            transaction.update(minorRef, {
              'current_balance': FieldValue.increment(transfer.amount),
              'updated_at': FieldValue.serverTimestamp(),
            });

            final transferRef = transfersCol.doc();
            transaction.set(transferRef, {
              'user_id': userId,
              'from_account_id': params.mainAccountId.trim(),
              'to_account_id': transfer.id,
              'amount_cop': transfer.amount,
              'performed_by_name': performedBy,
              'created_at': FieldValue.serverTimestamp(),
              'from_account_name': mainName,
              'to_account_name': transfer.name,
              'note': 'Fondo de apertura de turno',
              'shift_id': shiftId,
            });
          }
        }

        return shiftId;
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

        final openedField = data['opened_at'];
        DateTime? openedAt;
        if (openedField is Timestamp) {
          openedAt = openedField.toDate();
        }
        final closeBlocked = cashShiftCloseBlockedMessage(openedAt: openedAt);
        if (closeBlocked != null) {
          throw ValidationFailure(closeBlocked);
        }

        final openingBalances = CashShiftModel.copMapFromFirestore(
          data['opening_balances'],
        );
        final operatingOpenings = CashShiftModel.copMapFromFirestore(
          data['operating_openings'],
        );
        final arqueoAccountIds = cashShiftArqueoAccountIdsFromMaps(
          operatingOpenings: operatingOpenings,
          openingBalances: openingBalances,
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
        final arqueoVariances = filterVariancesForArqueoPersist(
          variances: variances,
          arqueoAccountIds: arqueoAccountIds,
        );
        final note = params.notes?.trim() ?? '';
        if (cashShiftCloseRequiresNotes(
          variances: variances,
          arqueoAccountIds: arqueoAccountIds,
          bankVarianceCop: params.bankVarianceCop,
        )) {
          if (note.isEmpty) {
            throw const ValidationFailure(
              'Indica una nota explicando la diferencia de caja.',
            );
          }
        }

        // Solo el efectivo contado físicamente (cuentas arqueadas) no puede ser
        // negativo. Las cuentas espejadas del ledger (p. ej. banco) guardan el
        // esperado, que sí puede ser negativo, por lo que no entran aquí.
        for (final accountId in arqueoAccountIds) {
          final counted = params.countedClosing[accountId];
          if (counted != null && counted < 0) {
            throw const ValidationFailure(
              'El efectivo contado no puede ser negativo.',
            );
          }
        }

        if (params.bankClosingBalanceCop != null &&
            params.bankClosingBalanceCop! < 0) {
          throw const ValidationFailure(
            'El saldo bancario de cierre no puede ser negativo.',
          );
        }

        final mainAccountId = (data['main_account_id'] as String?)?.trim() ?? '';
        final performedBy = params.closedByName.trim();

        if (operatingOpenings.isNotEmpty && mainAccountId.isNotEmpty) {
          final accountsCol = _firebaseService.firestore.collection(
            collectionNameFinancialAccounts,
          );
          final mainRef = accountsCol.doc(mainAccountId);
          final mainSnap = await transaction.get(mainRef);
          if (!mainSnap.exists) {
            throw const ValidationFailure('La caja mayor no existe.');
          }
          final mainData = mainSnap.data()!;
          _assertAccountOwnedByUser(mainData, userId);
          final mainName = (mainData['name'] as String?)?.trim() ?? '';

          final consolidationTransfers = <({
            String id,
            String name,
            int amount,
          })>[];

          for (final minorId in operatingOpenings.keys) {
            final amount = params.countedClosing[minorId] ?? 0;
            if (amount <= 0) continue;

            final minorRef = accountsCol.doc(minorId);
            final minorSnap = await transaction.get(minorRef);
            if (!minorSnap.exists) {
              throw const ValidationFailure('Una caja menor no existe.');
            }
            final minorData = minorSnap.data()!;
            _assertAccountOwnedByUser(minorData, userId);
            consolidationTransfers.add((
              id: minorId,
              name: (minorData['name'] as String?)?.trim() ?? '',
              amount: amount,
            ));
          }

          if (consolidationTransfers.isNotEmpty) {
            final transfersCol = _firebaseService.firestore.collection(
              collectionNameBalanceTransfers,
            );
            for (final transfer in consolidationTransfers) {
              final minorRef = accountsCol.doc(transfer.id);
              transaction.update(minorRef, {
                'current_balance': 0,
                'updated_at': FieldValue.serverTimestamp(),
              });
              transaction.update(mainRef, {
                'current_balance': FieldValue.increment(transfer.amount),
                'updated_at': FieldValue.serverTimestamp(),
              });

              final transferRef = transfersCol.doc();
              transaction.set(transferRef, {
                'user_id': userId,
                'from_account_id': transfer.id,
                'to_account_id': mainAccountId,
                'amount_cop': transfer.amount,
                'performed_by_name': performedBy,
                'created_at': FieldValue.serverTimestamp(),
                'from_account_name': transfer.name,
                'to_account_name': mainName,
                'note': 'Consolidación al cierre de turno',
                'shift_id': shiftId,
              });
            }
          }
        }

        final updatePayload = <String, dynamic>{
          'status': CashShiftStatus.closed.value,
          'closed_at': FieldValue.serverTimestamp(),
          'closed_by': params.closedBy.trim(),
          'closed_by_name': params.closedByName.trim(),
          'expected_closing': expectedClosing,
          'counted_closing': params.countedClosing,
          'variances': arqueoVariances,
          'notes': params.notes?.trim(),
          'updated_at': FieldValue.serverTimestamp(),
        };

        if (params.bankExpectedClosingCop != null) {
          updatePayload['bank_expected_closing_cop'] =
              params.bankExpectedClosingCop;
        }
        if (params.bankClosingBalanceCop != null) {
          updatePayload['bank_closing_balance_cop'] =
              params.bankClosingBalanceCop;
        }
        if (params.bankVarianceCop != null) {
          updatePayload['bank_variance_cop'] = params.bankVarianceCop;
        }

        transaction.update(shiftRef, updatePayload);
      });
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Último cierre real (`closed_at` más reciente) entre [docs] ya cargados.
  static ({DateTime? lastClosedAt, DateTime? lastOpenedAt})
  _lastClosedShiftTimesFromDocs(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    DateTime? lastClosedAt;
    DateTime? lastOpenedAt;
    for (final doc in docs) {
      final data = doc.data();
      final closedField = data['closed_at'];
      if (closedField is! Timestamp) continue;
      final closed = closedField.toDate();
      if (lastClosedAt == null || closed.isAfter(lastClosedAt)) {
        lastClosedAt = closed;
        final openedField = data['opened_at'];
        lastOpenedAt = openedField is Timestamp ? openedField.toDate() : null;
      }
    }
    return (lastClosedAt: lastClosedAt, lastOpenedAt: lastOpenedAt);
  }
}
