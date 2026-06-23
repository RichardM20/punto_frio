import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Abono bajo `daily_loans/{id}/payments`.
class DailyLoanPaymentModel {
  DailyLoanPaymentModel({
    required this.id,
    required this.amountCop,
    required this.capitalCop,
    required this.interestCop,
    required this.paymentMethod,
    required this.financialAccountId,
    required this.financialAccountName,
    required this.createdAt,
    this.shiftId,
  });

  final String id;
  final int amountCop;
  final int capitalCop;
  final int interestCop;
  final String paymentMethod;
  final String financialAccountId;
  final String financialAccountName;
  final DateTime createdAt;
  final String? shiftId;

  factory DailyLoanPaymentModel.fromMap(Map<String, dynamic> m, String id) {
    return DailyLoanPaymentModel(
      id: (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] as String : id,
      amountCop: (m['amount_cop'] as num?)?.toInt() ?? 0,
      capitalCop: (m['capital_cop'] as num?)?.toInt() ?? 0,
      interestCop: (m['interest_cop'] as num?)?.toInt() ?? 0,
      paymentMethod: (m['payment_method'] as String?) ?? '',
      financialAccountId: (m['financial_account_id'] as String?) ?? '',
      financialAccountName:
          (m['financial_account_name'] as String?)?.trim() ?? '',
      createdAt:
          dateTimeFromFirestoreField(m['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      shiftId: (m['shift_id'] as String?)?.trim(),
    );
  }
}
