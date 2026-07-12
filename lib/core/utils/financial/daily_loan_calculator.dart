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

/// Cálculos de préstamos cobra diarios.
///
/// Interés por cuota: [interestRatePercent] sobre el capital prestado completo
/// (mismo monto en cada cuota). Capital por cuota: reparto uniforme del principal.
class DailyLoanCalculator {
  const DailyLoanCalculator();

  static const defaultInterestRatePercent = 10.0;

  /// Días equivalentes del plazo.
  static int termDays({
    required DailyLoanTermUnit unit,
    required int termValue,
  }) {
    if (termValue <= 0) return 0;
    return switch (unit) {
      DailyLoanTermUnit.days => termValue,
      DailyLoanTermUnit.weeks => termValue * 7,
      DailyLoanTermUnit.biweekly => termValue * 15,
      DailyLoanTermUnit.months => termValue * 30,
    };
  }

  static double dailyRateFromPercent(double interestRatePercent) {
    return interestRatePercent / 100.0 / 30.0;
  }

  /// Interés de una cuota: % sobre el capital prestado (no sobre saldo pendiente).
  static int interestPerInstallmentCop({
    required int principalCop,
    required double interestRatePercent,
  }) {
    if (principalCop <= 0) return 0;
    return (principalCop * (interestRatePercent / 100.0)).round();
  }

  /// Interés total del préstamo (misma cuota de interés × número de cuotas).
  static int totalInterestCop({
    required int principalCop,
    required double interestRatePercent,
    required int installmentCount,
  }) {
    if (installmentCount <= 0) return 0;
    return interestPerInstallmentCop(
          principalCop: principalCop,
          interestRatePercent: interestRatePercent,
        ) *
        installmentCount;
  }

  /// Interés devengado variable sobre [principalBalanceCop] por [elapsedDays].
  ///
  /// Solo para préstamos legacy con [DailyLoanInterestMode.variable] en Firestore.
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

  /// Capital implícito cuando el usuario indica el total a cobrar (capital + interés).
  int derivePrincipalFromTotalDue({
    required int totalDueCop,
    required double interestRatePercent,
    required int installmentCount,
  }) {
    if (totalDueCop <= 0 || installmentCount <= 0) return 0;
    final factor = 1 + (interestRatePercent / 100.0) * installmentCount;
    if (factor <= 0) return 0;
    return (totalDueCop / factor).round();
  }

  /// Construye plan de cuotas desde [startDate].
  DailyLoanSchedulePreview buildSchedule({
    required int principalCop,
    required double interestRatePercent,
    required DailyLoanTermUnit termUnit,
    required int termValue,
    required int installmentCount,
    required DateTime startDate,
  }) {
    final days = termDays(unit: termUnit, termValue: termValue);
    final maturityAt = startDate.add(Duration(days: days));
    final count = installmentCount.clamp(1, 999);
    final interestEach = interestPerInstallmentCop(
      principalCop: principalCop,
      interestRatePercent: interestRatePercent,
    );
    final totalInterest = interestEach * count;
    final totalDue = principalCop + totalInterest;
    final capitalParts = splitCopEvenly(principalCop, count);
    final installments = List<DailyLoanInstallmentPreview>.generate(count, (
      i,
    ) {
      final installmentNumber = i + 1;
      final dayOffset = ((days * installmentNumber) / count).round();
      final capital = capitalParts[i];
      return DailyLoanInstallmentPreview(
        installmentNumber: installmentNumber,
        dueDate: startDate.add(Duration(days: dayOffset)),
        capitalCop: capital,
        interestCop: interestEach,
        totalCop: capital + interestEach,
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

  /// Monto máximo cobrable hoy en préstamo variable legacy.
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
