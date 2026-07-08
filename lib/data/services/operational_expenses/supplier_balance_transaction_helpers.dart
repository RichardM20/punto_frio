import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Escrituras transaccionales de saldo de proveedor (sin segunda transacción).
abstract final class SupplierBalanceTransactionHelpers {
  /// Lee el proveedor y valida pertenencia al [userId].
  static Future<
    ({
      DocumentReference<Map<String, dynamic>> ref,
      String supplierName,
      int outstandingBefore,
    })
  >
  assertSupplierReadableForUser({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required String supplierId,
    required String userId,
  }) async {
    final trimmedId = supplierId.trim();
    if (trimmedId.isEmpty) {
      throw const ValidationFailure('Selecciona un proveedor para la compra.');
    }
    final supplierRef = fs.collection(collectionNameSuppliers).doc(trimmedId);
    final supplierSnap = await transaction.get(supplierRef);
    if (!supplierSnap.exists || supplierSnap.data() == null) {
      throw const ValidationFailure('Proveedor no encontrado.');
    }
    final supplierData = supplierSnap.data()!;
    if ((supplierData['user_id'] as String?) != userId) {
      throw const ValidationFailure('No tienes permisos para este proveedor.');
    }
    final supplierName = (supplierData['name'] as String?) ?? '';
    final outstandingBefore =
        (supplierData['outstanding_debt_cop'] as num?)?.toInt() ?? 0;
    return (
      ref: supplierRef,
      supplierName: supplierName,
      outstandingBefore: outstandingBefore,
    );
  }

  /// Registra deuda nueva (`new_debt`) sin tocar cuentas financieras.
  static void applyNewDebtInTransaction({
    required Transaction transaction,
    required DocumentReference<Map<String, dynamic>> supplierRef,
    required String supplierName,
    required String userId,
    required int amountCop,
    required String note,
    String? shiftId,
    String? purchaseId,
    DateTime? movementDate,
  }) {
    if (amountCop <= 0) {
      throw const ValidationFailure('El valor debe ser mayor que cero.');
    }
    if (note.trim().isEmpty) {
      throw const ValidationFailure(
        'Debes escribir una nota para registrar el movimiento.',
      );
    }

    final movementRef = supplierRef
        .collection(collectionNameSupplierBalanceMovements)
        .doc();
    final movement = <String, dynamic>{
      'id': movementRef.id,
      'user_id': userId,
      'supplier_id': supplierRef.id,
      'supplier_name': supplierName,
      'movement_type': SupplierMovementType.newDebt.value,
      'amount_cop': amountCop,
      'note': note.trim(),
      'financial_account_id': '',
      'financial_account_name': '',
      'movement_date': Timestamp.fromDate(movementDate ?? DateTime.now()),
      'created_at': FieldValue.serverTimestamp(),
      ...firestoreShiftIdFields(shiftId),
    };
    if (purchaseId != null && purchaseId.trim().isNotEmpty) {
      movement['purchase_id'] = purchaseId.trim();
    }
    transaction.set(movementRef, movement);

    transaction.update(supplierRef, {
      'outstanding_debt_cop': FieldValue.increment(amountCop),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }
}
