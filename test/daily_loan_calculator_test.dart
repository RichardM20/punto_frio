import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_calculator.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';

void main() {
  const calculator = DailyLoanCalculator();

  group('DailyLoanCalculator per-installment interest', () {
    test('500k at 10% for 5 months yields 150k per cuota', () {
      final preview = calculator.buildSchedule(
        principalCop: 500000,
        interestRatePercent: 10,
        termUnit: DailyLoanTermUnit.months,
        termValue: 5,
        installmentCount: 5,
        startDate: DateTime(2026, 1, 1),
      );

      expect(preview.totalInterestCop, 250000);
      expect(preview.totalDueCop, 750000);
      expect(preview.installments.length, 5);
      for (final row in preview.installments) {
        expect(row.interestCop, 50000);
        expect(row.capitalCop, 100000);
        expect(row.totalCop, 150000);
      }
    });

    test('interest per cuota is rate on full principal regardless of unit', () {
      final weekly = calculator.buildSchedule(
        principalCop: 500000,
        interestRatePercent: 10,
        termUnit: DailyLoanTermUnit.weeks,
        termValue: 5,
        installmentCount: 5,
        startDate: DateTime(2026, 1, 1),
      );
      expect(weekly.installments.first.interestCop, 50000);
      expect(weekly.totalInterestCop, 250000);
    });

    test('derives principal from total due', () {
      final principal = calculator.derivePrincipalFromTotalDue(
        totalDueCop: 750000,
        interestRatePercent: 10,
        installmentCount: 5,
      );
      expect(principal, 500000);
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

    test('biweekly converts to days using x15', () {
      expect(
        DailyLoanCalculator.termDays(
          unit: DailyLoanTermUnit.biweekly,
          termValue: 4,
        ),
        60,
      );
    });

    test('biweekly schedule spaces installments every 15 days', () {
      final preview = calculator.buildSchedule(
        principalCop: 300000,
        interestRatePercent: 10,
        termUnit: DailyLoanTermUnit.biweekly,
        termValue: 2,
        installmentCount: 2,
        startDate: DateTime(2026, 1, 1),
      );

      expect(preview.installments.length, 2);
      expect(preview.installments[0].dueDate, DateTime(2026, 1, 16));
      expect(preview.installments[1].dueDate, DateTime(2026, 1, 31));
      expect(preview.maturityAt, DateTime(2026, 1, 31));
    });
  });

  group('DailyLoanCalculator legacy variable', () {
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
