import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  group('weightedUnitCostCop', () {
    test('S=0 uses only purchase line (L/U)', () {
      expect(
        weightedUnitCostCop(
          stockUnitsBefore: 0,
          costPerBoxCOPBefore: 0,
          purchaseLineTotalCop: 1000,
          purchaseUnits: 10,
        ),
        100,
      );
    });

    test('S>0 with zero prior cost (Cu=0) averages L/(S+U)', () {
      expect(
        weightedUnitCostCop(
          stockUnitsBefore: 10,
          costPerBoxCOPBefore: 0,
          purchaseLineTotalCop: 2000,
          purchaseUnits: 10,
        ),
        100,
      );
    });

    test('weighted blend with prior box cost', () {
      // S=10, Cu=2400/24=100, L=2150, U=10 → (1000+2150)/20 = 157.5 → 158
      expect(
        weightedUnitCostCop(
          stockUnitsBefore: 10,
          costPerBoxCOPBefore: 2400,
          purchaseLineTotalCop: 2150,
          purchaseUnits: 10,
        ),
        158,
      );
    });

    test('L=0 still runs (free line)', () {
      expect(
        weightedUnitCostCop(
          stockUnitsBefore: 5,
          costPerBoxCOPBefore: 2400,
          purchaseLineTotalCop: 0,
          purchaseUnits: 5,
        ),
        50,
      );
    });

    test('purchaseUnits <= 0 throws', () {
      expect(
        () => weightedUnitCostCop(
          stockUnitsBefore: 1,
          costPerBoxCOPBefore: 2400,
          purchaseLineTotalCop: 100,
          purchaseUnits: 0,
        ),
        throwsArgumentError,
      );
    });

    test('uses custom unitsPerBox for prior unit cost', () {
      expect(
        weightedUnitCostCop(
          stockUnitsBefore: 12,
          costPerBoxCOPBefore: 1200,
          purchaseLineTotalCop: 1200,
          purchaseUnits: 12,
          unitsPerBox: 12,
        ),
        100,
      );
    });
  });

  group('maybeWeightedPricingAfterPurchase', () {
    test('returns null when new box equals old', () {
      final p = ProductModel(
        id: '1',
        name: 'X',
        stockUnits: 24,
        minimumThreshold: 0,
        costPerBoxCOP: 2400,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      // Cu=100; need (10*100 + L)/20 = 100 → L = 1000 for U=10
      expect(
        maybeWeightedPricingAfterPurchase(
          productFromDoc: p,
          stockUnitsBefore: 10,
          purchaseTotalUnits: 10,
          purchaseTotalLineCostCop: 1000,
          minCostPerBoxDeltaCopForRetailPrices: 0,
        ),
        isNull,
      );
    });

    test('returns outcome when cost moves', () {
      final p = ProductModel(
        id: '1',
        name: 'X',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 0,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 0,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 48000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );
      expect(o, isNotNull);
      expect(o!.newCostPerBoxCOP, 48000);
      expect(o.newPricesMap, isNotNull);
      expect(o.newPricesMap!.length, greaterThanOrEqualTo(6));
    });

    test('min delta COP skips retail map but keeps new cost', () {
      final p = ProductModel(
        id: '1',
        name: 'X',
        stockUnits: 24,
        minimumThreshold: 0,
        costPerBoxCOP: 2400,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 24,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 2448,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );
      expect(o, isNotNull);
      expect(o!.newCostPerBoxCOP, 2424);
      expect(o.newPricesMap, isNull);
    });

    test('applyRetailPrices false yields null prices map', () {
      final p = ProductModel(
        id: '1',
        name: 'X',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 0,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 0,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 48000,
        applyRetailPricesFromWeightedCost: false,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );
      expect(o, isNotNull);
      expect(o!.newCostPerBoxCOP, 48000);
      expect(o.newPricesMap, isNull);
    });
  });

  group('ProductModel.suggestedPriceFromCostAndMarginPercent edge', () {
    test('margin >= 100 returns 0', () {
      expect(
        ProductModel.suggestedPriceFromCostAndMarginPercent(1000, 100),
        0,
      );
    });
  });
}
