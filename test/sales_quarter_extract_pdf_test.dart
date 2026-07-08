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
      lineRows: [
        SalesQuarterExtractLineRow(
          soldAt: DateTime(2026, 2, 10, 9, 0),
          productName: 'Cerveza',
          presentationLabel: 'Unidad',
          quantity: 4,
          subtotalCop: 100000,
        ),
      ],
    );

    final bytes = await const SalesQuarterExtractPdfBuilder().build(data);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
