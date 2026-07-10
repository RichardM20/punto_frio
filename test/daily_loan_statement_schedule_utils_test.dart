import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/daily_loan_statement_schedule_utils.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_installment_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_payment_model.dart';

DailyLoanInstallmentModel _inst({
  required int number,
  required DateTime due,
  int total = 200_000,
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

DailyLoanPaymentModel _payment({
  required String id,
  required int amount,
  required DateTime createdAt,
}) {
  return DailyLoanPaymentModel(
    id: id,
    amountCop: amount,
    capitalCop: amount,
    interestCop: 0,
    paymentMethod: 'cash',
    financialAccountId: 'fa1',
    financialAccountName: 'Caja',
    createdAt: createdAt,
  );
}

void main() {
  final installments = [
    _inst(number: 1, due: DateTime(2026, 1, 10)),
    _inst(number: 2, due: DateTime(2026, 1, 17)),
    _inst(number: 3, due: DateTime(2026, 1, 24)),
    _inst(number: 4, due: DateTime(2026, 1, 31)),
    _inst(number: 5, due: DateTime(2026, 2, 7)),
  ];

  group('buildDailyLoanStatementScheduleRows', () {
    test('sin abonos mantiene saldo total en cada fila', () {
      final rows = buildDailyLoanStatementScheduleRows(
        installments: installments,
        payments: const [],
        totalDueCop: 1_000_000,
      );

      expect(rows.length, 5);
      expect(rows.first.appliedPaymentCop, 0);
      expect(rows.first.paymentDate, isNull);
      expect(rows.first.remainingBalanceCop, 1_000_000);
      expect(rows.last.remainingBalanceCop, 1_000_000);
    });

    test('abono parcial en primera cuota reduce saldo', () {
      final rows = buildDailyLoanStatementScheduleRows(
        installments: installments,
        payments: [
          _payment(
            id: 'p1',
            amount: 150_000,
            createdAt: DateTime(2026, 1, 12),
          ),
        ],
        totalDueCop: 1_000_000,
      );

      expect(rows[0].appliedPaymentCop, 150_000);
      expect(rows[0].paymentDate, DateTime(2026, 1, 12));
      expect(rows[0].remainingBalanceCop, 850_000);
      expect(rows[1].appliedPaymentCop, 0);
      expect(rows[1].remainingBalanceCop, 850_000);
    });

    test('abono que cruza dos cuotas asigna montos y fechas correctamente', () {
      final rows = buildDailyLoanStatementScheduleRows(
        installments: installments,
        payments: [
          _payment(
            id: 'p1',
            amount: 200_000,
            createdAt: DateTime(2026, 1, 12),
          ),
          _payment(
            id: 'p2',
            amount: 150_000,
            createdAt: DateTime(2026, 1, 20),
          ),
        ],
        totalDueCop: 1_000_000,
      );

      expect(rows[0].appliedPaymentCop, 200_000);
      expect(rows[0].remainingBalanceCop, 800_000);
      expect(rows[1].appliedPaymentCop, 150_000);
      expect(rows[1].paymentDate, DateTime(2026, 1, 20));
      expect(rows[1].remainingBalanceCop, 650_000);
      expect(rows[2].appliedPaymentCop, 0);
      expect(rows[2].remainingBalanceCop, 650_000);
    });

    test('saldo final coincide con total menos abonos acumulados', () {
      final rows = buildDailyLoanStatementScheduleRows(
        installments: installments,
        payments: [
          _payment(
            id: 'p1',
            amount: 350_000,
            createdAt: DateTime(2026, 1, 12),
          ),
        ],
        totalDueCop: 1_000_000,
      );

      expect(rows.last.remainingBalanceCop, 650_000);
    });

    test('varios abonos en la misma cuota usa fecha del último abono', () {
      final rows = buildDailyLoanStatementScheduleRows(
        installments: installments,
        payments: [
          _payment(
            id: 'p1',
            amount: 80_000,
            createdAt: DateTime(2026, 1, 11),
          ),
          _payment(
            id: 'p2',
            amount: 70_000,
            createdAt: DateTime(2026, 1, 15),
          ),
        ],
        totalDueCop: 1_000_000,
      );

      expect(rows[0].appliedPaymentCop, 150_000);
      expect(rows[0].paymentDate, DateTime(2026, 1, 15));
      expect(rows[0].remainingBalanceCop, 850_000);
    });
  });

  group('sortPaymentsChronological', () {
    test('ordena del más antiguo al más reciente', () {
      final sorted = sortPaymentsChronological([
        _payment(
          id: 'p2',
          amount: 100,
          createdAt: DateTime(2026, 2, 1),
        ),
        _payment(
          id: 'p1',
          amount: 100,
          createdAt: DateTime(2026, 1, 1),
        ),
      ]);

      expect(sorted.first.id, 'p1');
      expect(sorted.last.id, 'p2');
    });
  });
}
