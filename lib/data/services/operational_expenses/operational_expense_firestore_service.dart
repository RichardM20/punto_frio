import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Persistencia de proveedores, movimientos de saldo y **gastos operativos** en Firestore.
class OperationalExpenseFirestoreService {
  /// Inyecta el acceso a Firestore y transacciones.
  OperationalExpenseFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  /// Crea un proveedor para [userId] y retorna su id.
  ///
  /// El alta crea solo la ficha base (nombre, teléfono y email opcionales).
  Future<String> createSupplier({
    required String userId,
    required String name,
    String phone = '',
    String email = '',
  }) async {
    try {
      final trimmedName = name.trim();
      if (trimmedName.isEmpty) {
        throw const ValidationFailure(
          'El nombre del proveedor es obligatorio.',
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
          'email': email.trim(),
          'outstanding_debt_cop': 0,
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });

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
  /// - [SupplierMovementType.newDebt]: suma a `outstanding_debt_cop` (obligación
  ///   reconocida). **No** modifica `financial_accounts`.
  /// - [SupplierMovementType.payment]: reduce `outstanding_debt_cop` hasta cero
  ///   y descuenta [current_balance] de la cuenta indicada.
  /// - [RegisterSupplierMovementParams.note] es obligatoria en ambos. Cuenta
  ///   financiera obligatoria **solo** en pago.
  Future<void> registerSupplierMovement({
    required String userId,
    required RegisterSupplierMovementParams params,
  }) async {
    try {
      if (params.movementType != SupplierMovementType.payment &&
          params.movementType != SupplierMovementType.newDebt) {
        throw const ValidationFailure('Tipo de movimiento no soportado.');
      }
      if (params.amountCop <= 0) {
        throw const ValidationFailure('El valor debe ser mayor que cero.');
      }
      if (params.note.trim().isEmpty) {
        throw const ValidationFailure(
          'Debes escribir una nota para registrar el movimiento.',
        );
      }
      final isPayment = params.movementType == SupplierMovementType.payment;
      final accountId = params.financialAccountId.trim();
      if (isPayment && accountId.isEmpty) {
        throw const ValidationFailure(
          'Selecciona la cuenta de la que sale el pago.',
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
        final outstandingBefore =
            (supplierData['outstanding_debt_cop'] as num?)?.toInt() ?? 0;
        final int outstandingAfter;
        if (params.movementType == SupplierMovementType.newDebt) {
          outstandingAfter = outstandingBefore + params.amountCop;
        } else {
          final next = outstandingBefore - params.amountCop;
          outstandingAfter = next < 0 ? 0 : next;
        }

        String financialAccountName = '';
        DocumentReference<Map<String, dynamic>>? accountRef;
        if (isPayment) {
          final account =
              await FinancialAccountTransactionHelpers.assertFinancialAccountForDebitWithSufficientBalance(
                transaction: transaction,
                fs: fs,
                accountId: accountId,
                userId: userId,
                amountCop: params.amountCop,
                insufficientBalanceMessage:
                    'Saldo insuficiente en la cuenta para registrar este pago.',
              );
          financialAccountName = account.name;
          accountRef = account.ref;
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
          'financial_account_id': isPayment ? accountId : '',
          'financial_account_name': financialAccountName,
          'movement_date': Timestamp.fromDate(params.movementDate),
          'created_at': FieldValue.serverTimestamp(),
          ...firestoreShiftIdFields(params.shiftId),
        });

        transaction.update(supplierRef, {
          'outstanding_debt_cop': outstandingAfter,
          'updated_at': FieldValue.serverTimestamp(),
        });

        if (isPayment) {
          FinancialAccountTransactionHelpers.decrementAccountBalance(
            transaction,
            accountRef!,
            params.amountCop,
          );
        }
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

  /// Crea documento en [collectionNameOperationalExpenses] y descuenta
  /// [current_balance] de la cuenta en la misma transacción (BR-G02–G04).
  ///
  /// No toca stock ni costos (BR-G01).
  Future<String> registerOperationalExpense({
    required String userId,
    required RegisterOperationalExpenseParams params,
  }) async {
    try {
      final desc = params.description.trim();
      if (desc.isEmpty) {
        throw const ValidationFailure('La descripción es obligatoria.');
      }
      if (params.amountCop <= 0) {
        throw const ValidationFailure('El monto debe ser mayor que cero.');
      }
      final aid = params.financialAccountId.trim();
      if (aid.isEmpty) {
        throw const ValidationFailure('Selecciona una cuenta financiera.');
      }

      return _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final account =
            await FinancialAccountTransactionHelpers.assertFinancialAccountForOperationalExpenseDebit(
              transaction: transaction,
              fs: fs,
              accountId: aid,
              userId: userId,
              amountCop: params.amountCop,
            );
        final expenseRef = fs
            .collection(collectionNameOperationalExpenses)
            .doc();
        transaction.set(expenseRef, {
          'id': expenseRef.id,
          'user_id': userId,
          'description': desc,
          'amount_cop': params.amountCop,
          'category': params.category.firestoreValue,
          'other_category_note': params.otherCategoryNote.trim(),
          'expense_date': Timestamp.fromDate(params.expenseDate),
          'financial_account_id': aid,
          'financial_account_name': account.name,
          'created_at': FieldValue.serverTimestamp(),
          'status': 'active',
          ...firestoreShiftIdFields(params.shiftId),
        });
        FinancialAccountTransactionHelpers.decrementAccountBalance(
          transaction,
          account.ref,
          params.amountCop,
        );
        return expenseRef.id;
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lista gastos por usuario y rango de [expense_date] (solo `active`).
  Future<List<Map<String, dynamic>>> getOperationalExpenses({
    required String userId,
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameOperationalExpenses)
          .where('user_id', isEqualTo: userId)
          .where('status', isEqualTo: 'active')
          .where(
            'expense_date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startInclusive),
          )
          .where('expense_date', isLessThan: Timestamp.fromDate(endExclusive))
          .orderBy('expense_date', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
