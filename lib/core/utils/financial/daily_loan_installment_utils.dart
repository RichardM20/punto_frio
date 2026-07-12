import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_calculator.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_installment_model.dart';

/// Estado visual de una fila del plan de cuotas.
enum DailyLoanInstallmentRowStatus {
  paid,
  due,
  upcoming,
}

/// Cuota vigente a cobrar según abonos acumulados y fecha.
class DailyLoanInstallmentDueInfo {
  const DailyLoanInstallmentDueInfo({
    required this.installment,
    required this.amountDueCop,
  });

  final DailyLoanInstallmentModel installment;
  final int amountDueCop;
}

/// Fila del plan con saldo aplicado y estado.
class DailyLoanInstallmentRowView {
  const DailyLoanInstallmentRowView({
    required this.installment,
    required this.status,
    required this.paidOnInstallmentCop,
    required this.remainingOnInstallmentCop,
    required this.isCurrent,
  });

  final DailyLoanInstallmentModel installment;
  final DailyLoanInstallmentRowStatus status;
  final int paidOnInstallmentCop;
  final int remainingOnInstallmentCop;
  final bool isCurrent;
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

List<DailyLoanInstallmentModel> sortInstallmentsByNumber(
  List<DailyLoanInstallmentModel> installments,
) {
  final sorted = [...installments];
  sorted.sort((a, b) => a.installmentNumber.compareTo(b.installmentNumber));
  return sorted;
}

/// Reparte [paidAmountCop] en orden de cuota y arma filas con estado.
List<DailyLoanInstallmentRowView> buildInstallmentRowViews({
  required List<DailyLoanInstallmentModel> installments,
  required int paidAmountCop,
  DateTime? asOf,
}) {
  if (installments.isEmpty) return const [];

  final sorted = sortInstallmentsByNumber(installments);
  final today = _dateOnly(asOf ?? DateTime.now());
  var applied = paidAmountCop;

  final unpaidRows = <DailyLoanInstallmentRowView>[];
  final rows = <DailyLoanInstallmentRowView>[];

  for (final installment in sorted) {
    final paidOnInstallment = applied >= installment.totalCop
        ? installment.totalCop
        : applied;
    final remaining = installment.totalCop - paidOnInstallment;
    applied = (applied - installment.totalCop).clamp(0, 1 << 30);

    final DailyLoanInstallmentRowStatus status;
    if (remaining <= 0) {
      status = DailyLoanInstallmentRowStatus.paid;
    } else {
      final dueDay = _dateOnly(installment.dueDate);
      status = dueDay.isAfter(today)
          ? DailyLoanInstallmentRowStatus.upcoming
          : DailyLoanInstallmentRowStatus.due;
    }

    final row = DailyLoanInstallmentRowView(
      installment: installment,
      status: status,
      paidOnInstallmentCop: paidOnInstallment,
      remainingOnInstallmentCop: remaining,
      isCurrent: false,
    );
    rows.add(row);
    if (remaining > 0) unpaidRows.add(row);
  }

  if (unpaidRows.isEmpty) return rows;

  final dueNow = unpaidRows
      .where((r) => r.status == DailyLoanInstallmentRowStatus.due)
      .toList();
  final current = dueNow.isNotEmpty ? dueNow.first : unpaidRows.first;
  final currentIndex = rows.indexWhere(
    (r) => r.installment.id == current.installment.id,
  );
  if (currentIndex < 0) return rows;

  rows[currentIndex] = DailyLoanInstallmentRowView(
    installment: current.installment,
    status: current.status,
    paidOnInstallmentCop: current.paidOnInstallmentCop,
    remainingOnInstallmentCop: current.remainingOnInstallmentCop,
    isCurrent: true,
  );
  return rows;
}

/// Primera cuota pendiente a la fecha (vencida o próxima en orden).
DailyLoanInstallmentDueInfo? resolveCurrentInstallmentDue({
  required List<DailyLoanInstallmentModel> installments,
  required int paidAmountCop,
  required int remainingAmountCop,
  DateTime? asOf,
}) {
  if (remainingAmountCop <= 0 || installments.isEmpty) return null;

  final rows = buildInstallmentRowViews(
    installments: installments,
    paidAmountCop: paidAmountCop,
    asOf: asOf,
  );
  DailyLoanInstallmentRowView? current;
  for (final row in rows) {
    if (row.isCurrent) {
      current = row;
      break;
    }
  }
  if (current == null || current.remainingOnInstallmentCop <= 0) return null;

  final amountDue = current.remainingOnInstallmentCop > remainingAmountCop
      ? remainingAmountCop
      : current.remainingOnInstallmentCop;

  return DailyLoanInstallmentDueInfo(
    installment: current.installment,
    amountDueCop: amountDue,
  );
}

/// Valida un abono libre contra el saldo pendiente total del préstamo.
String? validateLoanPaymentAmount({
  required int amountCop,
  required int remainingAmountCop,
}) {
  if (amountCop <= 0) return 'Indica un monto válido.';
  if (amountCop > remainingAmountCop) {
    return 'El abono supera el saldo pendiente del préstamo.';
  }
  return null;
}

/// Actualización de una cuota pendiente tras recalcular montos.
class DailyLoanInstallmentAmountUpdate {
  const DailyLoanInstallmentAmountUpdate({
    required this.installmentId,
    required this.capitalCop,
    required this.interestCop,
    required this.totalCop,
  });

  final String installmentId;
  final int capitalCop;
  final int interestCop;
  final int totalCop;
}

/// Recalcula montos de cuotas pendientes repartiendo [remainingAmountCop].
///
/// Cada cuota no saldada recibe lo ya abonado en ella más una parte igual del
/// saldo restante. Las cuotas ya pagadas conservan su monto original.
List<DailyLoanInstallmentAmountUpdate> buildPendingInstallmentAmountUpdates({
  required List<DailyLoanInstallmentModel> installments,
  required int paidAmountCop,
  required int remainingAmountCop,
  required bool hideInterestBreakdown,
}) {
  if (remainingAmountCop <= 0 || installments.isEmpty) return const [];

  final rows = buildInstallmentRowViews(
    installments: installments,
    paidAmountCop: paidAmountCop,
  );
  final pendingRows = rows
      .where((row) => row.remainingOnInstallmentCop > 0)
      .toList();
  if (pendingRows.isEmpty) return const [];

  final shares = DailyLoanCalculator.splitCopEvenly(
    remainingAmountCop,
    pendingRows.length,
  );

  return List<DailyLoanInstallmentAmountUpdate>.generate(pendingRows.length, (
    index,
  ) {
    final row = pendingRows[index];
    final installment = row.installment;
    final newTotal = row.paidOnInstallmentCop + shares[index];

    if (hideInterestBreakdown || installment.interestCop <= 0) {
      return DailyLoanInstallmentAmountUpdate(
        installmentId: installment.id,
        capitalCop: newTotal,
        interestCop: 0,
        totalCop: newTotal,
      );
    }

    final capitalRatio = installment.capitalCop / installment.totalCop;
    final capitalCop = (newTotal * capitalRatio).round().clamp(0, newTotal);
    final interestCop = newTotal - capitalCop;
    return DailyLoanInstallmentAmountUpdate(
      installmentId: installment.id,
      capitalCop: capitalCop,
      interestCop: interestCop,
      totalCop: newTotal,
    );
  });
}

@Deprecated('Use validateLoanPaymentAmount')
String? validateInstallmentScopedPayment({
  required int amountCop,
  required int remainingAmountCop,
  required DailyLoanInstallmentDueInfo? currentDue,
  required bool settleFullBalance,
}) {
  return validateLoanPaymentAmount(
    amountCop: amountCop,
    remainingAmountCop: remainingAmountCop,
  );
}
