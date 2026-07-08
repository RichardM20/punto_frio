import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/debtor_statement_pdf_builder.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

DebtModel _openDebt({
  required String id,
  required int total,
  required int paid,
  required DateTime createdAt,
}) {
  return DebtModel(
    id: id,
    userId: 'u1',
    debtorId: 'd1',
    debtorName: 'Juan Pérez',
    status: DebtStatus.open,
    totalAmountCop: total,
    paidAmountCop: paid,
    remainingAmountCop: total - paid,
    createdAt: createdAt,
    closedAt: null,
    saleId: null,
    lineDocumentIds: const [],
    paymentDocumentIds: const [],
    linesCount: 1,
  );
}

Future<void> expectValidPdf(DebtorStatementData data) async {
  final bytes = await const DebtorStatementPdfBuilder().build(data);
  expect(bytes, isNotEmpty);
  expect(String.fromCharCodes(bytes.take(4)), '%PDF');
}

void main() {
  test('DebtorStatementPdfBuilder produces valid PDF with one debt and payments',
      () async {
    final data = DebtorStatementData(
      debtor: DebtorModel(
        id: 'd1',
        userId: 'u1',
        name: 'Juan Pérez',
        phone: '3001234567',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
      ),
      generatedAt: DateTime(2026, 6, 1, 10, 30),
      businessDisplayName: 'Mi negocio',
      sections: [
        DebtStatementSection(
          debt: _openDebt(
            id: 'debt1',
            total: 50000,
            paid: 20000,
            createdAt: DateTime(2026, 5, 10),
          ),
          lines: [
            DebtLineModel(
              id: 'l1',
              productId: 'p1',
              productNameSnapshot: 'Cerveza lata',
              unitType: 'sale_presentation',
              temperature: Temperature.cold,
              quantity: 2,
              unitsDiscounted: 2,
              unitPriceCop: 25000,
              lineTotalCop: 50000,
              sortOrder: 0,
              presentationName: 'Unidad',
            ),
          ],
          payments: [
            DebtPaymentModel(
              id: 'pay1',
              amountCop: 20000,
              paymentMethod: 'cash',
              paymentMethodLabel: 'Efectivo',
              financialAccountId: 'fa1',
              financialAccountName: 'Caja',
              financialAccountType: 'cash',
              createdAt: DateTime(2026, 5, 15),
            ),
          ],
        ),
      ],
    );

    await expectValidPdf(data);
    expect(data.totalDebtCop, 50000);
    expect(data.totalPaidCop, 20000);
    expect(data.totalRemainingCop, 30000);
  });

  test('DebtorStatementPdfBuilder produces valid PDF with multiple debts', () async {
    final data = DebtorStatementData(
      debtor: DebtorModel(
        id: 'd1',
        userId: 'u1',
        name: 'Juan Pérez',
        phone: '',
        createdAt: DateTime(2026, 4, 1),
        updatedAt: DateTime(2026, 4, 1),
      ),
      generatedAt: DateTime(2026, 6, 1, 10, 30),
      sections: [
        DebtStatementSection(
          debt: _openDebt(
            id: 'debt1',
            total: 50000,
            paid: 20000,
            createdAt: DateTime(2026, 5, 10),
          ),
          lines: const [],
          payments: const [],
        ),
        DebtStatementSection(
          debt: _openDebt(
            id: 'debt2',
            total: 30000,
            paid: 0,
            createdAt: DateTime(2026, 5, 20),
          ),
          lines: [
            DebtLineModel(
              id: 'l2',
              productId: 'p2',
              productNameSnapshot: 'Agua',
              unitType: 'sale_presentation',
              temperature: Temperature.ambient,
              quantity: 1,
              unitsDiscounted: 1,
              unitPriceCop: 30000,
              lineTotalCop: 30000,
              sortOrder: 0,
              presentationName: 'Unidad',
            ),
          ],
          payments: const [],
        ),
      ],
    );

    await expectValidPdf(data);
    expect(data.sections.length, 2);
    expect(data.totalDebtCop, 80000);
    expect(data.totalPaidCop, 20000);
    expect(data.totalRemainingCop, 60000);
  });

  test('DebtorStatementPdfBuilder produces valid PDF when no open debts', () async {
    final data = DebtorStatementData(
      debtor: null,
      generatedAt: DateTime(2026, 6, 1, 10, 30),
      sections: const [],
    );

    await expectValidPdf(data);
    expect(data.totalRemainingCop, 0);
  });
}
