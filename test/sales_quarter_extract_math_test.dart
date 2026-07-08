import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sales_quarter_extract_math.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('composeSalesQuarterExtractData lists sale lines with dates and prices', () {
    const quarter = QuarterPeriod(year: 2026, quarter: 1);

    final sales = [
      SaleModel(
        id: 's1',
        userName: 'Ana',
        total: 50000,
        totalFinal: 50000,
        subtotalBeforeDiscount: 50000,
        discountAmount: 0,
        itemsCount: 1,
        description: 'Cerveza',
        paymentMode: 'single',
        date: DateTime(2026, 2, 1, 10, 30),
      ),
      SaleModel(
        id: 's2',
        userName: 'Ana',
        total: 30000,
        totalFinal: 30000,
        subtotalBeforeDiscount: 30000,
        discountAmount: 0,
        itemsCount: 1,
        description: 'Agua',
        paymentMode: 'single',
        date: DateTime(2026, 3, 15, 18, 0),
      ),
    ];

    final detailsBySale = [
      [
        SaleDetailModel(
          id: 'd1',
          productId: 'p1',
          productName: 'Cerveza lata',
          quantity: 2,
          subtotal: 50000,
          temperature: 'cold',
          unitType: 'sale_presentation',
          unitsDeducted: 2,
          presentationName: 'Unidad',
        ),
      ],
      [
        SaleDetailModel(
          id: 'd2',
          productId: 'p2',
          productName: 'Agua',
          quantity: 3,
          subtotal: 30000,
          temperature: 'cold',
          unitType: 'sale_presentation',
          unitsDeducted: 3,
          presentationName: 'Unidad',
        ),
      ],
    ];

    final data = composeSalesQuarterExtractData(
      quarter: quarter,
      generatedAt: DateTime(2026, 3, 31),
      businessDisplayName: 'Negocio',
      sales: sales,
      detailsBySale: detailsBySale,
    );

    expect(data.totalVentasCop, 80000);
    expect(data.transactionCount, 2);
    expect(data.lineRows.length, 2);
    expect(data.lineRows.first.soldAt, DateTime(2026, 2, 1, 10, 30));
    expect(data.lineRows.first.productName, 'Cerveza lata');
    expect(data.lineRows.first.unitPriceCop, 25000);
    expect(data.lineRows.last.subtotalCop, 30000);
  });
}
