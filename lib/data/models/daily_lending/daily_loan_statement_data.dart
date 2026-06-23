import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_installment_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_payment_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/loan_borrower_model.dart';

/// DTO para PDF de estado de cuenta de cobra diarios.
class DailyLoanStatementData {
  const DailyLoanStatementData({
    required this.businessDisplayName,
    required this.borrower,
    required this.loan,
    required this.installments,
    required this.payments,
    required this.generatedAt,
  });

  final String businessDisplayName;
  final LoanBorrowerModel? borrower;
  final DailyLoanModel loan;
  final List<DailyLoanInstallmentModel> installments;
  final List<DailyLoanPaymentModel> payments;
  final DateTime generatedAt;
}
