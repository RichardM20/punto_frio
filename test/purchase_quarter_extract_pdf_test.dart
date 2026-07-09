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
          productsDescription: '2 six Agua, 1 und Cerveza',
          itemsCount: 2,
          totalCostCop: 80000,
        ),
      ],
    );

    final bytes = await const PurchaseQuarterExtractPdfBuilder().build(data);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('PurchaseQuarterExtractPdfBuilder handles many transactions', () async {
    final rows = List<PurchaseQuarterExtractTransactionRow>.generate(
      250,
      (index) => PurchaseQuarterExtractTransactionRow(
        purchasedAt: DateTime(2026, 2, 1).add(Duration(days: index % 28)),
        supplierName: 'Proveedor $index',
        productsDescription: '1 und Producto $index',
        itemsCount: 2,
        totalCostCop: 20000 + index,
      ),
    );

    final data = PurchaseQuarterExtractData(
      quarter: QuarterPeriod(year: 2026, quarter: 1),
      generatedAt: DateTime(2026, 3, 15),
      businessDisplayName: 'Mi negocio',
      totalCompradoCop: rows.fold<int>(0, (sum, row) => sum + row.totalCostCop),
      transactionCount: rows.length,
      transactionRows: rows,
    );

    final bytes = await const PurchaseQuarterExtractPdfBuilder().build(data);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
