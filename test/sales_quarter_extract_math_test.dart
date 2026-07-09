import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sales_quarter_extract_math.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('composeSalesQuarterExtractData lists sale transactions from headers', () {
    const quarter = QuarterPeriod(year: 2026, quarter: 1);

    final sales = [
      SaleModel(
        id: 's1',
        userName: 'Ana',
        total: 50000,
        totalFinal: 50000,
        subtotalBeforeDiscount: 50000,
        discountAmount: 0,
        itemsCount: 2,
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
        description: '',
        paymentMode: 'single',
        date: DateTime(2026, 3, 15, 18, 0),
      ),
    ];

    final data = composeSalesQuarterExtractData(
      quarter: quarter,
      generatedAt: DateTime(2026, 3, 31),
      businessDisplayName: 'Negocio',
      sales: sales,
    );

    expect(data.totalVentasCop, 80000);
    expect(data.transactionCount, 2);
    expect(data.transactionRows.length, 2);
    expect(data.transactionRows.first.soldAt, DateTime(2026, 3, 15, 18, 0));
    expect(data.transactionRows.first.description, 'Ana');
    expect(data.transactionRows.last.description, 'Cerveza');
    expect(data.transactionRows.last.totalCop, 50000);
  });
}
