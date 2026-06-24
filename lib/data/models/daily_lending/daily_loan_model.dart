import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';
import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Cabecera de préstamo (`daily_loans`).
class DailyLoanModel {
  DailyLoanModel({
    required this.id,
    required this.userId,
    required this.operatorUserId,
    required this.operatorName,
    required this.borrowerId,
    required this.borrowerName,
    required this.principalCop,
    required this.interestRatePercent,
    required this.interestMode,
    required this.termUnit,
    required this.termValue,
    required this.installmentCount,
    required this.disbursementAccountId,
    required this.disbursementAccountName,
    required this.totalInterestCop,
    required this.totalDueCop,
    required this.paidAmountCop,
    required this.remainingAmountCop,
    required this.accruedInterestCop,
    required this.status,
    required this.disbursedAt,
    required this.maturityAt,
    required this.createdAt,
    required this.isScheduleEstimated,
    this.amountInputMode = DailyLoanAmountInputMode.principal,
  });

  final String id;
  final String userId;
  final String operatorUserId;
  final String operatorName;
  final String borrowerId;
  final String borrowerName;
  final int principalCop;
  final double interestRatePercent;
  final DailyLoanInterestMode interestMode;
  final DailyLoanTermUnit termUnit;
  final int termValue;
  final int installmentCount;
  final String disbursementAccountId;
  final String disbursementAccountName;
  final int totalInterestCop;
  final int totalDueCop;
  final int paidAmountCop;
  final int remainingAmountCop;
  final int accruedInterestCop;
  final DailyLoanStatus status;
  final DateTime disbursedAt;
  final DateTime maturityAt;
  final DateTime createdAt;
  final bool isScheduleEstimated;
  final DailyLoanAmountInputMode amountInputMode;

  bool get isActive => status == DailyLoanStatus.active;

  /// Préstamo pactado por monto total: ocultar desglose de capital/interés en UI.
  bool get hideInterestBreakdown =>
      amountInputMode == DailyLoanAmountInputMode.totalDue;

  factory DailyLoanModel.fromMap(Map<String, dynamic> m, String id) {
    return DailyLoanModel(
      id: (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] as String : id,
      userId: (m['user_id'] as String?) ?? '',
      operatorUserId: (m['operator_user_id'] as String?) ?? '',
      operatorName: (m['operator_name'] as String?)?.trim() ?? '',
      borrowerId: (m['borrower_id'] as String?) ?? '',
      borrowerName: (m['borrower_name'] as String?)?.trim() ?? '',
      principalCop: (m['principal_cop'] as num?)?.toInt() ?? 0,
      interestRatePercent: (m['interest_rate_percent'] as num?)?.toDouble() ?? 0,
      interestMode: DailyLoanInterestMode.fromString(
        m['interest_mode'] as String?,
      ),
      termUnit: DailyLoanTermUnit.fromString(m['term_unit'] as String?),
      termValue: (m['term_value'] as num?)?.toInt() ?? 0,
      installmentCount: (m['installment_count'] as num?)?.toInt() ?? 1,
      disbursementAccountId: (m['disbursement_account_id'] as String?) ?? '',
      disbursementAccountName:
          (m['disbursement_account_name'] as String?)?.trim() ?? '',
      totalInterestCop: (m['total_interest_cop'] as num?)?.toInt() ?? 0,
      totalDueCop: (m['total_due_cop'] as num?)?.toInt() ?? 0,
      paidAmountCop: (m['paid_amount_cop'] as num?)?.toInt() ?? 0,
      remainingAmountCop: (m['remaining_amount_cop'] as num?)?.toInt() ?? 0,
      accruedInterestCop: (m['accrued_interest_cop'] as num?)?.toInt() ?? 0,
      status: DailyLoanStatus.fromString(m['status'] as String?),
      disbursedAt:
          dateTimeFromFirestoreField(m['disbursed_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      maturityAt:
          dateTimeFromFirestoreField(m['maturity_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      createdAt:
          dateTimeFromFirestoreField(m['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isScheduleEstimated: m['is_schedule_estimated'] as bool? ?? false,
      amountInputMode: DailyLoanAmountInputMode.fromString(
        m['amount_input_mode'] as String?,
      ),
    );
  }
}
