import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('buildWeightedPurchasePreview aggregates and matches effects', () {
    final p = ProductModel(
      id: 'a',
      name: 'Cerveza X',
      stockUnits: 0,
      minimumThreshold: 0,
      costPerBoxCOP: 0,
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
    final rows = buildWeightedPurchasePreview(
      aggregated: {
        'a': (totalUnits: 24, totalLineCostCop: 48000),
      },
      productById: {'a': p},
      minCostDeltaForRetailPrices: 0,
    );
    expect(rows, hasLength(1));
    expect(rows.single.retailEffect,
        PurchaseWeightedPreviewRetailEffect.pricesRecalculated);
    expect(rows.single.newCostPerBoxCOP, 48000);
    expect(rows.single.newPricesByKey, isNotNull);
  });

  test('buildWeightedPurchasePreview respects per-product retail off', () {
    final p = ProductModel(
      id: 'a',
      name: 'Cerveza X',
      stockUnits: 0,
      minimumThreshold: 0,
      costPerBoxCOP: 0,
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
    final rows = buildWeightedPurchasePreview(
      aggregated: {
        'a': (totalUnits: 24, totalLineCostCop: 48000),
      },
      productById: {'a': p},
      applyRetailPricesByProductId: const {'a': false},
      minCostDeltaForRetailPrices: 0,
    );
    expect(rows.single.retailEffect,
        PurchaseWeightedPreviewRetailEffect.costOnly);
    expect(rows.single.newPricesByKey, isNull);
  });
}
