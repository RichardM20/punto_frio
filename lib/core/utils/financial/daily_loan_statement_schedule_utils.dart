import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_installment_utils.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_installment_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_payment_model.dart';

/// Fila del PDF de estado de cuenta: cuota, abono aplicado y saldo decreciente.
class DailyLoanStatementScheduleRow {
  const DailyLoanStatementScheduleRow({
    required this.installmentNumber,
    required this.dueDate,
    required this.installmentAmountCop,
    required this.paymentDate,
    required this.appliedPaymentCop,
    required this.remainingBalanceCop,
  });

  final int installmentNumber;
  final DateTime dueDate;
  final int installmentAmountCop;

  /// Fecha del último abono que afectó esta cuota; `null` si no tiene abono.
  final DateTime? paymentDate;
  final int appliedPaymentCop;
  final int remainingBalanceCop;
}

/// Ordena pagos del más antiguo al más reciente.
List<DailyLoanPaymentModel> sortPaymentsChronological(
  List<DailyLoanPaymentModel> payments,
) {
  final sorted = [...payments];
  sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return sorted;
}

/// Arma filas del PDF cruzando cuotas con abonos y saldo pendiente decreciente.
///
/// Reparte abonos en orden cronológico sobre cuotas en orden ascendente.
/// Un abono puede cubrir varias cuotas o dejar una cuota parcial.
/// Si varios abonos afectan la misma cuota, [DailyLoanStatementScheduleRow.paymentDate]
/// es la fecha del último abono aplicado a esa cuota.
List<DailyLoanStatementScheduleRow> buildDailyLoanStatementScheduleRows({
  required List<DailyLoanInstallmentModel> installments,
  required List<DailyLoanPaymentModel> payments,
  required int totalDueCop,
}) {
  if (installments.isEmpty) return const [];

  final sortedInstallments = sortInstallmentsByNumber(installments);
  final sortedPayments = sortPaymentsChronological(payments);

  var paymentIndex = 0;
  var remainingInCurrentPayment = 0;
  DateTime? currentPaymentDate;
  var totalApplied = 0;

  final rows = <DailyLoanStatementScheduleRow>[];

  for (final installment in sortedInstallments) {
    var appliedOnInstallment = 0;
    DateTime? lastPaymentDateOnInstallment;
    var needed = installment.totalCop;

    while (needed > 0 && paymentIndex < sortedPayments.length) {
      if (remainingInCurrentPayment <= 0) {
        final payment = sortedPayments[paymentIndex];
        remainingInCurrentPayment = payment.amountCop;
        currentPaymentDate = payment.createdAt;
      }

      final take = remainingInCurrentPayment < needed
          ? remainingInCurrentPayment
          : needed;

      appliedOnInstallment += take;
      remainingInCurrentPayment -= take;
      needed -= take;
      lastPaymentDateOnInstallment = currentPaymentDate;

      if (remainingInCurrentPayment <= 0) {
        paymentIndex++;
        currentPaymentDate = null;
      }
    }

    totalApplied += appliedOnInstallment;
    final remainingBalance = totalDueCop - totalApplied;

    rows.add(
      DailyLoanStatementScheduleRow(
        installmentNumber: installment.installmentNumber,
        dueDate: installment.dueDate,
        installmentAmountCop: installment.totalCop,
        paymentDate: lastPaymentDateOnInstallment,
        appliedPaymentCop: appliedOnInstallment,
        remainingBalanceCop: remainingBalance < 0 ? 0 : remainingBalance,
      ),
    );
  }

  return rows;
}
