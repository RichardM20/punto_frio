import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_calculator.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';

void main() {
  const calculator = DailyLoanCalculator();

  group('DailyLoanCalculator fixed monthly', () {
    test('calculates 10% for 1 month on 1_000_000', () {
      final interest = DailyLoanCalculator.fixedTotalInterestCop(
        principalCop: 1000000,
        interestRatePercent: 10,
        unit: DailyLoanTermUnit.months,
        termValue: 1,
      );
      expect(interest, 100000);
      final preview = calculator.buildSchedule(
        principalCop: 1000000,
        interestRatePercent: 10,
        interestMode: DailyLoanInterestMode.fixed,
        termUnit: DailyLoanTermUnit.months,
        termValue: 1,
        installmentCount: 2,
        startDate: DateTime(2026, 1, 1),
      );
      expect(preview.totalDueCop, 1100000);
      expect(preview.installments.length, 2);
      expect(
        preview.installments.fold<int>(0, (s, i) => s + i.totalCop),
        1100000,
      );
    });

    test('days convert to months using /30', () {
      final interest = DailyLoanCalculator.fixedTotalInterestCop(
        principalCop: 300000,
        interestRatePercent: 10,
        unit: DailyLoanTermUnit.days,
        termValue: 30,
      );
      expect(interest, 30000);
    });

    test('weeks convert to days using x7', () {
      expect(
        DailyLoanCalculator.termDays(
          unit: DailyLoanTermUnit.weeks,
          termValue: 4,
        ),
        28,
      );
    });

    test('derives principal from total due fixed 1 month 10%', () {
      const calculator = DailyLoanCalculator();
      final principal = calculator.derivePrincipalFromTotalDue(
        totalDueCop: 1100000,
        interestRatePercent: 10,
        interestMode: DailyLoanInterestMode.fixed,
        termUnit: DailyLoanTermUnit.months,
        termValue: 1,
      );
      expect(principal, 1000000);
    });
  });

  group('DailyLoanCalculator variable', () {
    test('daily accrual on principal', () {
      final interest = DailyLoanCalculator.variableAccruedInterestCop(
        principalBalanceCop: 1000000,
        interestRatePercent: 10,
        elapsedDays: 30,
      );
      expect(interest, 100000);
    });
  });

  group('splitCopEvenly', () {
    test('last installment absorbs remainder', () {
      final parts = DailyLoanCalculator.splitCopEvenly(100, 3);
      expect(parts, [33, 33, 34]);
    });
  });
}
