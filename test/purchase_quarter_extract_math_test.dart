import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/purchase/purchase_quarter_extract_math.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('composePurchaseQuarterExtractData lists purchase transactions', () {
    const quarter = QuarterPeriod(year: 2026, quarter: 1);

    final purchases = [
      PurchaseModel(
        id: 'pu1',
        userId: 'u1',
        userName: 'Ana',
        totalCost: 30000,
        itemsCount: 1,
        description: '1 six Agua',
        paymentMode: 'single',
        date: DateTime(2026, 2, 1),
        supplierId: 'sup1',
        supplierName: 'Distribuidora Norte',
      ),
    ];

    final data = composePurchaseQuarterExtractData(
      quarter: quarter,
      generatedAt: DateTime(2026, 3, 1),
      businessDisplayName: 'Negocio',
      purchases: purchases,
    );

    expect(data.totalCompradoCop, 30000);
    expect(data.transactionCount, 1);
    expect(data.transactionRows.length, 1);
    expect(data.transactionRows.first.supplierName, 'Distribuidora Norte');
    expect(data.transactionRows.first.productsDescription, '1 six Agua');
    expect(data.transactionRows.first.totalCostCop, 30000);
  });
}
