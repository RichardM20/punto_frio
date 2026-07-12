import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_installment_utils.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_installment_model.dart';

DailyLoanInstallmentModel _inst({
  required int number,
  required DateTime due,
  int total = 10_000,
}) {
  return DailyLoanInstallmentModel(
    id: 'i$number',
    installmentNumber: number,
    dueDate: due,
    capitalCop: total,
    interestCop: 0,
    totalCop: total,
    isEstimated: false,
  );
}

void main() {
  group('resolveCurrentInstallmentDue', () {
    final installments = [
      _inst(number: 1, due: DateTime(2026, 1, 10)),
      _inst(number: 2, due: DateTime(2026, 2, 10)),
      _inst(number: 3, due: DateTime(2026, 3, 10)),
    ];

    test('first unpaid installment when none paid', () {
      final due = resolveCurrentInstallmentDue(
        installments: installments,
        paidAmountCop: 0,
        remainingAmountCop: 30_000,
        asOf: DateTime(2026, 2, 15),
      );
      expect(due?.installment.installmentNumber, 1);
      expect(due?.amountDueCop, 10_000);
    });

    test('next installment after one fully paid', () {
      final due = resolveCurrentInstallmentDue(
        installments: installments,
        paidAmountCop: 10_000,
        remainingAmountCop: 20_000,
        asOf: DateTime(2026, 2, 15),
      );
      expect(due?.installment.installmentNumber, 2);
      expect(due?.amountDueCop, 10_000);
    });

    test('partial payment reduces current cuota amount', () {
      final due = resolveCurrentInstallmentDue(
        installments: installments,
        paidAmountCop: 4_000,
        remainingAmountCop: 26_000,
        asOf: DateTime(2026, 1, 15),
      );
      expect(due?.installment.installmentNumber, 1);
      expect(due?.amountDueCop, 6_000);
    });

    test('caps amount by remaining loan balance', () {
      final due = resolveCurrentInstallmentDue(
        installments: installments,
        paidAmountCop: 28_000,
        remainingAmountCop: 2_000,
        asOf: DateTime(2026, 3, 15),
      );
      expect(due?.installment.installmentNumber, 3);
      expect(due?.amountDueCop, 2_000);
    });
  });

  group('validateLoanPaymentAmount', () {
    test('rejects invalid or excessive amounts', () {
      expect(
        validateLoanPaymentAmount(amountCop: 0, remainingAmountCop: 20_000),
        isNotNull,
      );
      expect(
        validateLoanPaymentAmount(amountCop: 21_000, remainingAmountCop: 20_000),
        isNotNull,
      );
    });

    test('allows free payment up to remaining balance', () {
      expect(
        validateLoanPaymentAmount(amountCop: 8_000, remainingAmountCop: 20_000),
        isNull,
      );
      expect(
        validateLoanPaymentAmount(amountCop: 20_000, remainingAmountCop: 20_000),
        isNull,
      );
    });
  });

  group('buildPendingInstallmentAmountUpdates', () {
    final installments = [
      _inst(number: 1, due: DateTime(2026, 1, 10), total: 24_000),
      _inst(number: 2, due: DateTime(2026, 2, 10), total: 24_000),
    ];

    test('redistributes remaining balance across pending installments', () {
      final updates = buildPendingInstallmentAmountUpdates(
        installments: installments,
        paidAmountCop: 15_000,
        remainingAmountCop: 33_000,
        hideInterestBreakdown: true,
      );

      expect(updates.length, 2);
      expect(updates[0].installmentId, 'i1');
      expect(updates[0].totalCop, 31_500);
      expect(updates[1].installmentId, 'i2');
      expect(updates[1].totalCop, 16_500);
    });

    test('keeps single pending installment when previous cuota is paid', () {
      final updates = buildPendingInstallmentAmountUpdates(
        installments: installments,
        paidAmountCop: 30_000,
        remainingAmountCop: 18_000,
        hideInterestBreakdown: true,
      );

      expect(updates.length, 1);
      expect(updates.single.installmentId, 'i2');
      expect(updates.single.totalCop, 24_000);
    });

    test('returns empty list when loan is fully paid', () {
      final updates = buildPendingInstallmentAmountUpdates(
        installments: installments,
        paidAmountCop: 48_000,
        remainingAmountCop: 0,
        hideInterestBreakdown: true,
      );

      expect(updates, isEmpty);
    });
  });
}
