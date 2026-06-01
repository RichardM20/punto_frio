import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/debtor_statement_pdf_builder.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('DebtorStatementPdfBuilder produces valid PDF bytes', () async {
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
          debt: DebtModel(
            id: 'debt1',
            userId: 'u1',
            debtorId: 'd1',
            debtorName: 'Juan Pérez',
            status: DebtStatus.open,
            totalAmountCop: 50000,
            paidAmountCop: 20000,
            remainingAmountCop: 30000,
            createdAt: DateTime(2026, 5, 10),
            closedAt: null,
            saleId: null,
            lineDocumentIds: const [],
            paymentDocumentIds: const [],
            linesCount: 1,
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

    final bytes = await const DebtorStatementPdfBuilder().build(data);

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
