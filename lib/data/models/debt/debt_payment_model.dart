import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Abono registrado bajo [collectionNameDebtPayments].
class DebtPaymentModel {
  /// Crea el modelo de abono.
  DebtPaymentModel({
    required this.id,
    required this.amountCop,
    required this.paymentMethod,
    required this.paymentMethodLabel,
    required this.financialAccountId,
    required this.financialAccountName,
    required this.financialAccountType,
    required this.createdAt,
  });

  final String id;
  final int amountCop;
  final String paymentMethod;
  final String paymentMethodLabel;
  final String financialAccountId;
  final String financialAccountName;
  final String financialAccountType;
  final DateTime createdAt;

  /// Parse desde subcolección `payments`.
  factory DebtPaymentModel.fromMap(Map<String, dynamic> m) {
    return DebtPaymentModel(
      id: (m['id'] as String?) ?? '',
      amountCop: (m['amount_cop'] as num?)?.toInt() ?? 0,
      paymentMethod: (m['payment_method'] as String?) ?? '',
      paymentMethodLabel: (m['payment_method_label'] as String?) ?? '',
      financialAccountId: (m['financial_account_id'] as String?) ?? '',
      financialAccountName: (m['financial_account_name'] as String?) ?? '',
      financialAccountType: (m['financial_account_type'] as String?) ?? '',
      createdAt:
          dateTimeFromFirestoreField(m['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  /// Convierte el abono persistido a [PaymentSplit] para consolidación o venta ledger.
  PaymentSplit toPaymentSplit() {
    final label = paymentMethodLabel.trim().isNotEmpty
        ? paymentMethodLabel
        : AccountType.fromValue(paymentMethod).displayName;
    return PaymentSplit(
      financialAccountId: financialAccountId,
      financialAccountName: financialAccountName,
      amountCop: amountCop,
      paymentMethod: paymentMethod,
      paymentMethodLabel: label,
    );
  }
}
