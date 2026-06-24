import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Parámetros para crear deudor de cobra diarios.
class CreateLoanBorrowerParams {
  const CreateLoanBorrowerParams({
    required this.fullName,
    required this.address,
    required this.phone,
    this.latitude,
    this.longitude,
  });

  final String fullName;
  final String address;
  final String phone;
  final double? latitude;
  final double? longitude;
}

/// Parámetros para crear préstamo y desembolsar capital.
class CreateDailyLoanParams {
  const CreateDailyLoanParams({
    required this.borrowerId,
    required this.principalCop,
    required this.interestRatePercent,
    required this.interestMode,
    required this.termUnit,
    required this.termValue,
    required this.installmentCount,
    required this.disbursementAccountId,
    this.amountInputMode = DailyLoanAmountInputMode.principal,
    this.totalDueCop,
  });

  final String borrowerId;
  final int principalCop;
  final double interestRatePercent;
  final DailyLoanInterestMode interestMode;
  final DailyLoanTermUnit termUnit;
  final int termValue;
  final int installmentCount;
  final String disbursementAccountId;
  final DailyLoanAmountInputMode amountInputMode;

  /// Monto total pactado cuando [amountInputMode] es [DailyLoanAmountInputMode.totalDue].
  final int? totalDueCop;
}

/// Parámetros para registrar abono de préstamo.
class RegisterDailyLoanPaymentParams {
  const RegisterDailyLoanPaymentParams({
    required this.loanId,
    required this.amountCop,
    required this.split,
    this.shiftId,
  });

  final String loanId;
  final int amountCop;
  final PaymentSplit split;
  final String? shiftId;
}
