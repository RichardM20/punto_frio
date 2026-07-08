import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/sales_quarter_extract_pdf_builder.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_quarter_extract_data.dart';

void main() {
  test('SalesQuarterExtractPdfBuilder produces valid PDF bytes', () async {
    final data = SalesQuarterExtractData(
      quarter: QuarterPeriod(year: 2026, quarter: 1),
      generatedAt: DateTime(2026, 3, 15),
      businessDisplayName: 'Mi negocio',
      totalVentasCop: 100000,
      transactionCount: 2,
      transactionRows: [
        SalesQuarterExtractTransactionRow(
          soldAt: DateTime(2026, 2, 10, 9, 0),
          description: 'Cerveza',
          itemsCount: 4,
          totalCop: 100000,
        ),
      ],
    );

    final bytes = await const SalesQuarterExtractPdfBuilder().build(data);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('SalesQuarterExtractPdfBuilder handles many transactions', () async {
    final rows = List<SalesQuarterExtractTransactionRow>.generate(
      250,
      (index) => SalesQuarterExtractTransactionRow(
        soldAt: DateTime(2026, 2, 1).add(Duration(hours: index)),
        description: 'Venta $index',
        itemsCount: 1,
        totalCop: 10000 + index,
      ),
    );

    final data = SalesQuarterExtractData(
      quarter: QuarterPeriod(year: 2026, quarter: 1),
      generatedAt: DateTime(2026, 3, 15),
      businessDisplayName: 'Mi negocio',
      totalVentasCop: rows.fold<int>(0, (sum, row) => sum + row.totalCop),
      transactionCount: rows.length,
      transactionRows: rows,
    );

    final bytes = await const SalesQuarterExtractPdfBuilder().build(data);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
