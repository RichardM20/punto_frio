import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/services/inventory_period/inventory_period_math.dart';

void main() {
  group('inventory_period_math', () {
    test('computeInventoryPeriodLine infiere ventas y margen', () {
      final product = _product(unitPrice: 2000, costPerBox: 24_000);
      final line = computeInventoryPeriodLine(
        productId: 'p1',
        productName: 'Cerveza',
        openingUnits: 100,
        purchasedUnits: 50,
        closingUnits: 40,
        product: product,
      );
      expect(line.inferredSoldUnits, 110);
      expect(line.inferredRevenueCop, 110 * 2000);
      expect(line.inferredCmvCop, 110 * 1000);
      expect(line.inferredMarginCop, line.inferredRevenueCop - line.inferredCmvCop);
      expect(line.hasCountAnomaly, isFalse);
    });

    test('inferredSold negativo marca anomalía y no suma ingreso', () {
      final product = _product(unitPrice: 2000, costPerBox: 24_000);
      final line = computeInventoryPeriodLine(
        productId: 'p1',
        productName: 'Cerveza',
        openingUnits: 10,
        purchasedUnits: 0,
        closingUnits: 50,
        product: product,
      );
      expect(line.hasCountAnomaly, isTrue);
      expect(line.inferredRevenueCop, 0);
    });

    test('inventoryPeriodTotalsFromLines aplica descuento', () {
      final lines = [
        computeInventoryPeriodLine(
          productId: 'p1',
          productName: 'A',
          openingUnits: 10,
          purchasedUnits: 0,
          closingUnits: 0,
          product: _product(unitPrice: 1000, costPerBox: 12_000),
        ),
      ];
      final totals = inventoryPeriodTotalsFromLines(
        lines: lines,
        periodDiscountCop: 5000,
      );
      expect(totals.grossMarginCop, totals.totalInferredRevenueCop - totals.totalInferredCmvCop);
      expect(totals.netMarginCop, totals.grossMarginCop - 5000);
    });
  });
}

ProductModel _product({required int unitPrice, required int costPerBox}) {
  return ProductModel(
    id: 'p1',
    name: 'Prod',
    stockUnits: 0,
    minimumThreshold: 0,
    unitsPerBox: 24,
    costPerBoxCOP: costPerBox,
    pricingMode: 'single',
    salePresentations: [
      SalePresentationModel(
        id: 'unit',
        name: 'Unidad',
        conversionFactor: 1,
        priceSingleCop: unitPrice,
      ),
    ],
  );
}
