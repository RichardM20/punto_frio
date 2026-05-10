import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Operaciones compartidas sobre [collectionNameFinancialAccounts] dentro de una
/// [Transaction] de Firestore (validación + lectura previa a escritura).
///
/// Centraliza la lógica duplicada entre ventas, compras y futuros flujos (p. ej. abonos de deuda).
class FinancialAccountTransactionHelpers {
  FinancialAccountTransactionHelpers._();

  /// Referencia a la cuenta con [accountId] (trim).
  static DocumentReference<Map<String, dynamic>> financialAccountDoc(
    FirebaseFirestore fs,
    String accountId,
  ) {
    return fs.collection(collectionNameFinancialAccounts).doc(accountId.trim());
  }

  static Future<
    ({DocumentReference<Map<String, dynamic>> ref, Map<String, dynamic> data})
  >
  _readAndValidateAccountForSplit({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required PaymentSplit split,
    required String userId,
  }) async {
    final ref = financialAccountDoc(fs, split.financialAccountId);
    final accountSnap = await transaction.get(ref);
    if (!accountSnap.exists) {
      throw const ValidationFailure('La cuenta financiera no existe.');
    }
    final accData = accountSnap.data()!;
    if (accData['is_active'] != true) {
      throw const ValidationFailure('La cuenta financiera no está activa.');
    }
    final accUserId = accData['user_id'] as String?;
    if (accUserId != null && accUserId.isNotEmpty && accUserId != userId) {
      throw const ValidationFailure('La cuenta no pertenece a este usuario.');
    }
    final accType = AccountType.fromValue(
      accData['account_type'] as String? ?? 'cash',
    );
    final splitType = AccountType.fromValue(split.paymentMethod);
    if (accType != splitType) {
      throw const ValidationFailure(
        'El tipo de cuenta no coincide con el método de pago del tramo.',
      );
    }
    return (ref: ref, data: accData);
  }

  /// Lee la cuenta, valida existencia, actividad, propiedad y coherencia tipo/método del tramo
  /// (venta: acreditación). Retorna la referencia para [transaction.update].
  ///
  /// Lanza [ValidationFailure] con los mismos criterios que [SalesFirestoreService.saveSale].
  static Future<DocumentReference<Map<String, dynamic>>>
  assertAccountReadableForSaleCredit({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required PaymentSplit split,
    required String userId,
  }) async {
    final r = await _readAndValidateAccountForSplit(
      transaction: transaction,
      fs: fs,
      split: split,
      userId: userId,
    );
    return r.ref;
  }

  /// Igual que validación de venta y además exige saldo suficiente para débito (compra).
  ///
  /// Lanza [ValidationFailure] si el saldo es menor al monto del tramo.
  static Future<DocumentReference<Map<String, dynamic>>>
  assertAccountReadableForPurchaseDebit({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required PaymentSplit split,
    required String userId,
  }) async {
    final r = await _readAndValidateAccountForSplit(
      transaction: transaction,
      fs: fs,
      split: split,
      userId: userId,
    );
    final balance = (r.data['current_balance'] as num?)?.toInt() ?? 0;
    if (balance < split.amountCop) {
      throw const ValidationFailure(
        'Saldo insuficiente en una de las cuentas para esta compra.',
      );
    }
    return r.ref;
  }

  /// Acredita COP en cuenta (venta / abono).
  static void incrementAccountBalance(
    Transaction transaction,
    DocumentReference<Map<String, dynamic>> accountRef,
    int amountCop,
  ) {
    transaction.update(accountRef, {
      'current_balance': FieldValue.increment(amountCop),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  /// Débito COP en cuenta (compra).
  static void decrementAccountBalance(
    Transaction transaction,
    DocumentReference<Map<String, dynamic>> accountRef,
    int amountCop,
  ) {
    transaction.update(accountRef, {
      'current_balance': FieldValue.increment(-amountCop),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  /// Cuenta activa del usuario con [current_balance] ≥ [amountCop] (egreso genérico).
  ///
  /// No valida tipo de cuenta vs método de pago (a diferencia de compras/ventas).
  static Future<({DocumentReference<Map<String, dynamic>> ref, String name})>
  assertFinancialAccountForDebitWithSufficientBalance({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required String accountId,
    required String userId,
    required int amountCop,
    required String insufficientBalanceMessage,
  }) async {
    final ref = financialAccountDoc(fs, accountId);
    final snap = await transaction.get(ref);
    if (!snap.exists || snap.data() == null) {
      throw const ValidationFailure('La cuenta financiera no existe.');
    }
    final data = snap.data()!;
    if (data['is_active'] != true) {
      throw const ValidationFailure('La cuenta financiera no está activa.');
    }
    final accUserId = data['user_id'] as String?;
    if (accUserId != null && accUserId.isNotEmpty && accUserId != userId) {
      throw const ValidationFailure('La cuenta no pertenece a este usuario.');
    }
    final balance = (data['current_balance'] as num?)?.toInt() ?? 0;
    if (balance < amountCop) {
      throw ValidationFailure(insufficientBalanceMessage);
    }
    final name = (data['name'] as String?)?.trim() ?? '';
    return (ref: ref, name: name.isEmpty ? 'Cuenta' : name);
  }

  /// Lee cuenta financiera para egreso de **gasto operativo**: existe, activa,
  /// pertenece a [userId] y [current_balance] ≥ [amountCop].
  ///
  /// No valida tipo de cuenta vs método de pago (a diferencia de compras/ventas).
  static Future<({DocumentReference<Map<String, dynamic>> ref, String name})>
  assertFinancialAccountForOperationalExpenseDebit({
    required Transaction transaction,
    required FirebaseFirestore fs,
    required String accountId,
    required String userId,
    required int amountCop,
  }) async {
    return assertFinancialAccountForDebitWithSufficientBalance(
      transaction: transaction,
      fs: fs,
      accountId: accountId,
      userId: userId,
      amountCop: amountCop,
      insufficientBalanceMessage:
          'Saldo insuficiente en la cuenta para registrar este gasto.',
    );
  }
}
