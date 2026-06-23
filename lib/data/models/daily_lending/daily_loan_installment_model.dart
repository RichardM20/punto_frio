import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Cuota planificada bajo `daily_loans/{id}/installments`.
class DailyLoanInstallmentModel {
  DailyLoanInstallmentModel({
    required this.id,
    required this.installmentNumber,
    required this.dueDate,
    required this.capitalCop,
    required this.interestCop,
    required this.totalCop,
    required this.isEstimated,
  });

  final String id;
  final int installmentNumber;
  final DateTime dueDate;
  final int capitalCop;
  final int interestCop;
  final int totalCop;
  final bool isEstimated;

  factory DailyLoanInstallmentModel.fromMap(Map<String, dynamic> m, String id) {
    return DailyLoanInstallmentModel(
      id: (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] as String : id,
      installmentNumber: (m['installment_number'] as num?)?.toInt() ?? 0,
      dueDate:
          dateTimeFromFirestoreField(m['due_date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      capitalCop: (m['capital_cop'] as num?)?.toInt() ?? 0,
      interestCop: (m['interest_cop'] as num?)?.toInt() ?? 0,
      totalCop: (m['total_cop'] as num?)?.toInt() ?? 0,
      isEstimated: m['is_estimated'] as bool? ?? false,
    );
  }
}
