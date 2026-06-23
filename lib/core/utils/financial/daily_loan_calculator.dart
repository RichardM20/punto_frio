import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';

/// Fila de cuota calculada para preview o persistencia.
class DailyLoanInstallmentPreview {
  const DailyLoanInstallmentPreview({
    required this.installmentNumber,
    required this.dueDate,
    required this.capitalCop,
    required this.interestCop,
    required this.totalCop,
    required this.isEstimated,
  });

  final int installmentNumber;
  final DateTime dueDate;
  final int capitalCop;
  final int interestCop;
  final int totalCop;
  final bool isEstimated;
}

/// Resultado del cálculo de un préstamo.
class DailyLoanSchedulePreview {
  const DailyLoanSchedulePreview({
    required this.principalCop,
    required this.totalInterestCop,
    required this.totalDueCop,
    required this.maturityAt,
    required this.installments,
    required this.isEstimated,
  });

  final int principalCop;
  final int totalInterestCop;
  final int totalDueCop;
  final DateTime maturityAt;
  final List<DailyLoanInstallmentPreview> installments;
  final bool isEstimated;
}

/// Cálculos de interés fijo (mensual) y variable (devengo diario).
class DailyLoanCalculator {
  const DailyLoanCalculator();

  static const defaultInterestRatePercent = 10.0;

  /// Meses equivalentes del plazo.
  static double termMonths({
    required DailyLoanTermUnit unit,
    required int termValue,
  }) {
    if (termValue <= 0) return 0;
    return unit == DailyLoanTermUnit.months ? termValue.toDouble() : termValue / 30.0;
  }

  /// Días equivalentes del plazo.
  static int termDays({
    required DailyLoanTermUnit unit,
    required int termValue,
  }) {
    if (termValue <= 0) return 0;
    return unit == DailyLoanTermUnit.days ? termValue : termValue * 30;
  }

  static double dailyRateFromPercent(double interestRatePercent) {
    return interestRatePercent / 100.0 / 30.0;
  }

  /// Interés total modo fijo: capital × % × meses.
  static int fixedTotalInterestCop({
    required int principalCop,
    required double interestRatePercent,
    required DailyLoanTermUnit unit,
    required int termValue,
  }) {
    if (principalCop <= 0) return 0;
    final months = termMonths(unit: unit, termValue: termValue);
    final interest = principalCop * (interestRatePercent / 100.0) * months;
    return interest.round();
  }

  /// Interés devengado variable sobre [principalBalanceCop] por [elapsedDays].
  static int variableAccruedInterestCop({
    required int principalBalanceCop,
    required double interestRatePercent,
    required int elapsedDays,
  }) {
    if (principalBalanceCop <= 0 || elapsedDays <= 0) return 0;
    final dailyRate = dailyRateFromPercent(interestRatePercent);
    return (principalBalanceCop * dailyRate * elapsedDays).round();
  }

  /// Reparte montos en [count] partes enteras COP; la última absorbe redondeo.
  static List<int> splitCopEvenly(int totalCop, int count) {
    if (count <= 0) return const [];
    if (totalCop <= 0) return List.filled(count, 0);
    final base = totalCop ~/ count;
    final remainder = totalCop - base * count;
    return List<int>.generate(
      count,
      (i) => base + (i == count - 1 ? remainder : 0),
    );
  }

  /// Construye plan de cuotas desde [startDate].
  DailyLoanSchedulePreview buildSchedule({
    required int principalCop,
    required double interestRatePercent,
    required DailyLoanInterestMode interestMode,
    required DailyLoanTermUnit termUnit,
    required int termValue,
    required int installmentCount,
    required DateTime startDate,
  }) {
    final days = termDays(unit: termUnit, termValue: termValue);
    final maturityAt = startDate.add(Duration(days: days));
    final count = installmentCount.clamp(1, 999);

    if (interestMode == DailyLoanInterestMode.fixed) {
      final totalInterest = fixedTotalInterestCop(
        principalCop: principalCop,
        interestRatePercent: interestRatePercent,
        unit: termUnit,
        termValue: termValue,
      );
      final totalDue = principalCop + totalInterest;
      final capitalParts = splitCopEvenly(principalCop, count);
      final interestParts = splitCopEvenly(totalInterest, count);
      final totalParts = splitCopEvenly(totalDue, count);
      final installments = List<DailyLoanInstallmentPreview>.generate(count, (
        i,
      ) {
        final installmentNumber = i + 1;
        final dayOffset = ((days * installmentNumber) / count).round();
        return DailyLoanInstallmentPreview(
          installmentNumber: installmentNumber,
          dueDate: startDate.add(Duration(days: dayOffset)),
          capitalCop: capitalParts[i],
          interestCop: interestParts[i],
          totalCop: totalParts[i],
          isEstimated: false,
        );
      });
      return DailyLoanSchedulePreview(
        principalCop: principalCop,
        totalInterestCop: totalInterest,
        totalDueCop: totalDue,
        maturityAt: maturityAt,
        installments: installments,
        isEstimated: false,
      );
    }

    final projectedInterest = variableAccruedInterestCop(
      principalBalanceCop: principalCop,
      interestRatePercent: interestRatePercent,
      elapsedDays: days,
    );
    final projectedTotal = principalCop + projectedInterest;
    final capitalParts = splitCopEvenly(principalCop, count);
    final interestParts = splitCopEvenly(projectedInterest, count);
    final totalParts = splitCopEvenly(projectedTotal, count);
    final installments = List<DailyLoanInstallmentPreview>.generate(count, (
      i,
    ) {
      final installmentNumber = i + 1;
      final dayOffset = ((days * installmentNumber) / count).round();
      return DailyLoanInstallmentPreview(
        installmentNumber: installmentNumber,
        dueDate: startDate.add(Duration(days: dayOffset)),
        capitalCop: capitalParts[i],
        interestCop: interestParts[i],
        totalCop: totalParts[i],
        isEstimated: true,
      );
    });
    return DailyLoanSchedulePreview(
      principalCop: principalCop,
      totalInterestCop: projectedInterest,
      totalDueCop: projectedTotal,
      maturityAt: maturityAt,
      installments: installments,
      isEstimated: true,
    );
  }

  /// Monto máximo cobrable hoy en préstamo variable (capital pendiente + interés devengado).
  int maxCollectibleCop({
    required int remainingPrincipalCop,
    required double interestRatePercent,
    required DateTime lastEventAt,
    required DateTime now,
    required int accruedInterestCopStored,
  }) {
    final elapsedDays = now.difference(lastEventAt).inDays;
    final newAccrual = variableAccruedInterestCop(
      principalBalanceCop: remainingPrincipalCop,
      interestRatePercent: interestRatePercent,
      elapsedDays: elapsedDays,
    );
    return remainingPrincipalCop + accruedInterestCopStored + newAccrual;
  }

  /// Reparte un abono entre interés devengado y capital.
  ({int interestPaidCop, int capitalPaidCop}) allocatePayment({
    required int amountCop,
    required int accruedInterestCop,
    required int remainingPrincipalCop,
  }) {
    final interestPaid = amountCop.clamp(0, accruedInterestCop);
    final capitalPaid = (amountCop - interestPaid).clamp(0, remainingPrincipalCop);
    return (interestPaidCop: interestPaid, capitalPaidCop: capitalPaid);
  }
}
