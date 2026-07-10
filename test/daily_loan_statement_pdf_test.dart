import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/daily_loan_statement_pdf_builder.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_installment_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_payment_model.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_statement_data.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/loan_borrower_model.dart';

DailyLoanModel _loan({
  required int totalDue,
  required int paid,
}) {
  return DailyLoanModel(
    id: 'loan1',
    userId: 'u1',
    operatorUserId: 'u1',
    operatorName: 'Operador',
    borrowerId: 'b1',
    borrowerName: 'María López',
    principalCop: totalDue,
    interestRatePercent: 10,
    interestMode: DailyLoanInterestMode.fixed,
    termUnit: DailyLoanTermUnit.weeks,
    termValue: 5,
    installmentCount: 5,
    disbursementAccountId: 'fa1',
    disbursementAccountName: 'Caja',
    totalInterestCop: 0,
    totalDueCop: totalDue,
    paidAmountCop: paid,
    remainingAmountCop: totalDue - paid,
    accruedInterestCop: 0,
    status: DailyLoanStatus.active,
    disbursedAt: DateTime(2026, 1, 1),
    maturityAt: DateTime(2026, 2, 7),
    createdAt: DateTime(2026, 1, 1),
    isScheduleEstimated: false,
  );
}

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

Future<void> expectValidPdf(DailyLoanStatementData data) async {
  final bytes = await const DailyLoanStatementPdfBuilder().build(data);
  expect(bytes, isNotEmpty);
  expect(String.fromCharCodes(bytes.take(4)), '%PDF');
}

void main() {
  test('DailyLoanStatementPdfBuilder produces valid PDF with schedule rows',
      () async {
    final data = DailyLoanStatementData(
      businessDisplayName: 'Mi negocio',
      borrower: LoanBorrowerModel(
        id: 'b1',
        userId: 'u1',
        operatorUserId: 'u1',
        operatorName: 'Operador',
        fullName: 'María López',
        phone: '3001234567',
        address: 'Calle 1 #2-3',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
      loan: _loan(totalDue: 1_000_000, paid: 350_000),
      installments: [
        _inst(number: 1, due: DateTime(2026, 1, 10)),
        _inst(number: 2, due: DateTime(2026, 1, 17)),
        _inst(number: 3, due: DateTime(2026, 1, 24)),
        _inst(number: 4, due: DateTime(2026, 1, 31)),
        _inst(number: 5, due: DateTime(2026, 2, 7)),
      ],
      payments: [
        DailyLoanPaymentModel(
          id: 'p1',
          amountCop: 200_000,
          capitalCop: 200_000,
          interestCop: 0,
          paymentMethod: 'cash',
          financialAccountId: 'fa1',
          financialAccountName: 'Caja',
          createdAt: DateTime(2026, 1, 12),
        ),
        DailyLoanPaymentModel(
          id: 'p2',
          amountCop: 150_000,
          capitalCop: 150_000,
          interestCop: 0,
          paymentMethod: 'cash',
          financialAccountId: 'fa1',
          financialAccountName: 'Caja',
          createdAt: DateTime(2026, 1, 20),
        ),
      ],
      generatedAt: DateTime(2026, 6, 1, 10, 30),
    );

    await expectValidPdf(data);
  });

  test('DailyLoanStatementPdfBuilder produces valid PDF without payments',
      () async {
    final data = DailyLoanStatementData(
      businessDisplayName: 'Mi negocio',
      borrower: null,
      loan: _loan(totalDue: 500_000, paid: 0),
      installments: [
        _inst(number: 1, due: DateTime(2026, 1, 10), total: 500_000),
      ],
      payments: const [],
      generatedAt: DateTime(2026, 6, 1, 10, 30),
    );

    await expectValidPdf(data);
  });

  test('DailyLoanStatementPdfBuilder produces valid PDF in total-due mode',
      () async {
    final loan = _loan(totalDue: 500_000, paid: 100_000);
    final totalDueLoan = DailyLoanModel(
      id: loan.id,
      userId: loan.userId,
      operatorUserId: loan.operatorUserId,
      operatorName: loan.operatorName,
      borrowerId: loan.borrowerId,
      borrowerName: loan.borrowerName,
      principalCop: loan.principalCop,
      interestRatePercent: 0,
      interestMode: loan.interestMode,
      termUnit: loan.termUnit,
      termValue: loan.termValue,
      installmentCount: loan.installmentCount,
      disbursementAccountId: loan.disbursementAccountId,
      disbursementAccountName: loan.disbursementAccountName,
      totalInterestCop: 0,
      totalDueCop: loan.totalDueCop,
      paidAmountCop: loan.paidAmountCop,
      remainingAmountCop: loan.remainingAmountCop,
      accruedInterestCop: 0,
      status: loan.status,
      disbursedAt: loan.disbursedAt,
      maturityAt: loan.maturityAt,
      createdAt: loan.createdAt,
      isScheduleEstimated: false,
      amountInputMode: DailyLoanAmountInputMode.totalDue,
    );

    final data = DailyLoanStatementData(
      businessDisplayName: 'Mi negocio',
      borrower: null,
      loan: totalDueLoan,
      installments: [
        _inst(number: 1, due: DateTime(2026, 1, 10), total: 500_000),
      ],
      payments: [
        DailyLoanPaymentModel(
          id: 'p1',
          amountCop: 100_000,
          capitalCop: 100_000,
          interestCop: 0,
          paymentMethod: 'cash',
          financialAccountId: 'fa1',
          financialAccountName: 'Caja',
          createdAt: DateTime(2026, 1, 12, 15, 30),
        ),
      ],
      generatedAt: DateTime(2026, 6, 1, 10, 30),
    );

    await expectValidPdf(data);
  });
}
