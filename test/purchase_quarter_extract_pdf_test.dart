import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/purchase_quarter_extract_pdf_builder.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_quarter_extract_data.dart';

void main() {
  test('PurchaseQuarterExtractPdfBuilder produces valid PDF bytes', () async {
    final data = PurchaseQuarterExtractData(
      quarter: QuarterPeriod(year: 2026, quarter: 1),
      generatedAt: DateTime(2026, 3, 15),
      businessDisplayName: 'Mi negocio',
      totalCompradoCop: 80000,
      transactionCount: 1,
      transactionRows: [
        PurchaseQuarterExtractTransactionRow(
          purchasedAt: DateTime(2026, 2, 10),
          supplierName: 'Distribuidora Norte',
          itemsCount: 2,
          totalCostCop: 80000,
        ),
      ],
      productRows: [
        PurchaseQuarterExtractProductRow(
          productId: 'p1',
          productName: 'Agua',
          presentationLabel: 'Sixpack',
          quantity: 2,
          unitsAdded: 12,
          costoCop: 80000,
        ),
      ],
    );

    final bytes = await const PurchaseQuarterExtractPdfBuilder().build(data);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
