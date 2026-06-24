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

  group('validateInstallmentScopedPayment', () {
    final current = DailyLoanInstallmentDueInfo(
      installment: _inst(number: 2, due: DateTime(2026, 2, 1)),
      amountDueCop: 7_692,
    );

    test('rejects amount above current cuota', () {
      expect(
        validateInstallmentScopedPayment(
          amountCop: 8_000,
          remainingAmountCop: 20_000,
          currentDue: current,
          settleFullBalance: false,
        ),
        isNotNull,
      );
    });

    test('allows full settlement above cuota', () {
      expect(
        validateInstallmentScopedPayment(
          amountCop: 20_000,
          remainingAmountCop: 20_000,
          currentDue: current,
          settleFullBalance: true,
        ),
        isNull,
      );
    });
  });
}
