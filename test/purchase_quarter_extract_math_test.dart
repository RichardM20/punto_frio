import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/purchase/purchase_quarter_extract_math.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('composePurchaseQuarterExtractData aggregates products', () {
    const quarter = QuarterPeriod(year: 2026, quarter: 1);

    final purchases = [
      PurchaseModel(
        id: 'pu1',
        userId: 'u1',
        userName: 'Ana',
        totalCost: 30000,
        itemsCount: 1,
        description: 'Agua',
        paymentMode: 'single',
        date: DateTime(2026, 2, 1),
        supplierId: 'sup1',
        supplierName: 'Distribuidora Norte',
      ),
    ];

    final details = [
      PurchaseDetailModel(
        id: 'l1',
        productId: 'p2',
        productName: 'Agua',
        quantity: 1,
        totalCost: 30000,
        temperature: 'ambient',
        unitType: 'sale_presentation',
        unitsAdded: 6,
        presentationName: 'Sixpack',
      ),
    ];

    final data = composePurchaseQuarterExtractData(
      quarter: quarter,
      generatedAt: DateTime(2026, 3, 1),
      businessDisplayName: 'Negocio',
      purchases: purchases,
      allDetails: details,
    );

    expect(data.totalCompradoCop, 30000);
    expect(data.transactionCount, 1);
    expect(data.transactionRows.length, 1);
    expect(data.transactionRows.first.supplierName, 'Distribuidora Norte');
    expect(data.productRows.length, 1);
    expect(data.productRows.first.costoCop, 30000);
  });
}
