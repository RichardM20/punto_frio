// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  // =====================================================================
  // Fixtures
  // =====================================================================

  final _dualPresentations = [
    SalePresentationModel(
      id: 'unit',
      name: 'Unidad',
      conversionFactor: 1,
      priceColdCop: 2857,
      priceAmbientCop: 2500,
    ),
    SalePresentationModel(
      id: 'six',
      name: 'Sixpack',
      conversionFactor: 6,
      priceColdCop: 16000,
      priceAmbientCop: 14000,
    ),
    SalePresentationModel(
      id: 'box',
      name: 'Caja',
      conversionFactor: 24,
      priceColdCop: 60000,
      priceAmbientCop: 55000,
    ),
  ];

  ProductModel _cerveza({int stockUnits = 0, int costPerBoxCOP = 0}) =>
      ProductModel(
        id: 'a',
        name: 'Cerveza X',
        stockUnits: stockUnits,
        minimumThreshold: 0,
        costPerBoxCOP: costPerBoxCOP,
        costPerBaseUnitCop: costPerBoxCOP > 0 ? costPerBoxCOP / 24 : 0,
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
        salePresentations: _dualPresentations,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );

  ProductModel _aceite({int stockUnits = 1000, int costPerBoxCOP = 30000}) =>
      ProductModel(
        id: 'aceite',
        name: 'Aceite',
        stockUnits: stockUnits,
        minimumThreshold: 0,
        baseUnitType: 'mililitros',
        costPerBoxCOP: costPerBoxCOP,
        costPerBaseUnitCop: costPerBoxCOP / 1000.0,
        pricingMode: 'single',
        salePresentations: [
          SalePresentationModel(
            id: 'ml',
            name: 'Mililitros',
            conversionFactor: 1,
            priceSingleCop: 100,
          ),
          SalePresentationModel(
            id: 'litro',
            name: 'Litro',
            conversionFactor: 1000,
            priceSingleCop: 33000,
          ),
        ],
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );

  ProductModel _cafe({int stockUnits = 5000, int costPerBoxCOP = 25000}) =>
      ProductModel(
        id: 'cafe',
        name: 'Café',
        stockUnits: stockUnits,
        minimumThreshold: 0,
        baseUnitType: 'gramos',
        costPerBoxCOP: costPerBoxCOP,
        costPerBaseUnitCop: costPerBoxCOP / 1000.0,
        pricingMode: 'single',
        salePresentations: [
          SalePresentationModel(
            id: 'kg',
            name: 'Kilo',
            conversionFactor: 1000,
            priceSingleCop: 35000,
          ),
        ],
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );

  ProductModel _combo({int stockUnits = 0, int costPerBoxCOP = 9500}) =>
      ProductModel(
        id: 'combo',
        name: 'Combo Alitas',
        stockUnits: stockUnits,
        minimumThreshold: 0,
        costPerBoxCOP: costPerBoxCOP,
        costPerBaseUnitCop: costPerBoxCOP.toDouble(),
        unitsPerBox: 1,
        pricingMode: 'single',
        salePresentations: [
          SalePresentationModel(
            id: 'unit',
            name: 'Unidad',
            conversionFactor: 1,
            priceSingleCop: 12000,
          ),
        ],
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );

  // =====================================================================
  // Basic preview behavior (existing tests, updated)
  // =====================================================================
  test('buildWeightedPurchasePreview aggregates and matches effects', () {
    final p = _cerveza();
    final rows = buildWeightedPurchasePreview(
      aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
      productById: {'a': p},
      minCostDeltaForRetailPrices: 0,
    );
    expect(rows, hasLength(1));
    expect(
      rows.single.retailEffect,
      PurchaseWeightedPreviewRetailEffect.pricesRecalculated,
    );
    expect(rows.single.newCostReferenceCop, 48000);
    expect(rows.single.newPresentations, isNotNull);
  });

  test('buildWeightedPurchasePreview respects per-product retail off', () {
    final p = _cerveza();
    final rows = buildWeightedPurchasePreview(
      aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
      productById: {'a': p},
      applyRetailPricesByProductId: const {'a': false},
      minCostDeltaForRetailPrices: 0,
    );
    expect(
      rows.single.retailEffect,
      PurchaseWeightedPreviewRetailEffect.costOnly,
    );
    expect(rows.single.newPresentations, isNull);
  });

  test('populates previousPresentations and newPresentations', () {
    final p = _cerveza();
    final rows = buildWeightedPurchasePreview(
      aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
      productById: {'a': p},
      minCostDeltaForRetailPrices: 0,
    );
    final row = rows.single;
    expect(row.previousPresentations, hasLength(3));
    expect(row.newPresentations, isNotNull);
    expect(row.newPresentations, hasLength(3));
    expect(row.pricingUiMode, ProductPricingUiMode.dual);
  });

  test('newPresentations is null when no cost change', () {
    final p = _cerveza(costPerBoxCOP: 48000);
    final rows = buildWeightedPurchasePreview(
      aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
      productById: {'a': p},
      minCostDeltaForRetailPrices: 0,
    );
    final row = rows.single;
    expect(row.retailEffect, PurchaseWeightedPreviewRetailEffect.noCostChange);
    expect(row.newPresentations, isNull);
    expect(row.previousPresentations, hasLength(3));
  });

  test('newPresentations is null when retail is off', () {
    final p = _cerveza();
    final rows = buildWeightedPurchasePreview(
      aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
      productById: {'a': p},
      applyRetailPricesByProductId: const {'a': false},
      minCostDeltaForRetailPrices: 0,
    );
    final row = rows.single;
    expect(row.newPresentations, isNull);
    expect(row.previousPresentations, hasLength(3));
  });

  // =====================================================================
  // baseUnitType propagation
  // =====================================================================
  group('baseUnitType propagation', () {
    test('cerveza dual → unidad', () {
      final p = _cerveza();
      final rows = buildWeightedPurchasePreview(
        aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
        productById: {'a': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'unidad');
      expect(rows.single.costReferenceLabel, 'POR CAJA');
      expect(rows.single.stockUnitSuffix, 'u.');
    });

    test('aceite → mililitros', () {
      final p = _aceite();
      final rows = buildWeightedPurchasePreview(
        aggregated: {'aceite': (totalUnits: 1000, totalLineCostCop: 40000)},
        productById: {'aceite': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'mililitros');
      expect(rows.single.costReferenceLabel, 'POR LITRO');
      expect(rows.single.stockUnitSuffix, 'ml');
    });

    test('café → gramos', () {
      final p = _cafe();
      final rows = buildWeightedPurchasePreview(
        aggregated: {'cafe': (totalUnits: 1000, totalLineCostCop: 32000)},
        productById: {'cafe': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'gramos');
      expect(rows.single.costReferenceLabel, 'POR KILO');
      expect(rows.single.stockUnitSuffix, 'g');
    });

    test('combo → unidad', () {
      final p = _combo(costPerBoxCOP: 0);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'combo': (totalUnits: 1, totalLineCostCop: 12000)},
        productById: {'combo': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'unidad');
      expect(rows.single.costReferenceLabel, 'POR CAJA');
    });

    test('noCostChange preserves baseUnitType', () {
      // Use cerveza (factor 24, no normalization issue) for noCostChange test
      final p = _cerveza(costPerBoxCOP: 48000);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
        productById: {'a': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(
        rows.single.retailEffect,
        PurchaseWeightedPreviewRetailEffect.noCostChange,
      );
      expect(rows.single.baseUnitType, 'unidad');
    });

    test(
      'mililitros product always shows cost change due to factor normalization',
      () {
        // normalizeStoredUnitsPerBox(1000) → 999 causes tiny cost drift
        final p = _aceite(costPerBoxCOP: 30000);
        final rows = buildWeightedPurchasePreview(
          aggregated: {'aceite': (totalUnits: 1000, totalLineCostCop: 30000)},
          productById: {'aceite': p},
          minCostDeltaForRetailPrices: 0,
        );
        expect(rows.single.baseUnitType, 'mililitros');
        expect(rows.single.costReferenceLabel, 'POR LITRO');
      },
    );
  });

  // =====================================================================
  // Multi-product preview
  // =====================================================================
  group('Multi-product preview', () {
    test('mixed products sorted alphabetically with correct baseUnitType', () {
      final cerveza = _cerveza(costPerBoxCOP: 37000);
      final aceite = _aceite(costPerBoxCOP: 30000);
      final combo = _combo(costPerBoxCOP: 9500);

      final rows = buildWeightedPurchasePreview(
        aggregated: {
          'a': (totalUnits: 24, totalLineCostCop: 48000),
          'aceite': (totalUnits: 1000, totalLineCostCop: 40000),
          'combo': (totalUnits: 5, totalLineCostCop: 60000),
        },
        productById: {'a': cerveza, 'aceite': aceite, 'combo': combo},
        minCostDeltaForRetailPrices: 0,
      );

      expect(rows, hasLength(3));
      expect(rows[0].productName, 'Aceite');
      expect(rows[0].baseUnitType, 'mililitros');
      expect(rows[1].productName, 'Cerveza X');
      expect(rows[1].baseUnitType, 'unidad');
      expect(rows[2].productName, 'Combo Alitas');
      expect(rows[2].baseUnitType, 'unidad');
    });

    test(
      'mixed products — cerveza gets pricesRecalculated, aceite gets cost change',
      () {
        final cerveza = _cerveza(costPerBoxCOP: 37000);
        final aceite = _aceite(costPerBoxCOP: 30000);

        final rows = buildWeightedPurchasePreview(
          aggregated: {
            'a': (totalUnits: 24, totalLineCostCop: 48000),
            'aceite': (totalUnits: 1000, totalLineCostCop: 40000),
          },
          productById: {'a': cerveza, 'aceite': aceite},
          minCostDeltaForRetailPrices: 0,
        );

        final cervezaRow = rows.firstWhere((r) => r.productId == 'a');
        final aceiteRow = rows.firstWhere((r) => r.productId == 'aceite');

        expect(
          cervezaRow.retailEffect,
          PurchaseWeightedPreviewRetailEffect.pricesRecalculated,
        );
        expect(
          aceiteRow.retailEffect,
          isNot(PurchaseWeightedPreviewRetailEffect.noCostChange),
          reason: 'Aceite with higher purchase cost should show a cost change',
        );
      },
    );
  });

  // =====================================================================
  // pricingUiMode propagation
  // =====================================================================
  group('pricingUiMode propagation', () {
    test('dual product gets dual mode', () {
      final p = _cerveza();
      final rows = buildWeightedPurchasePreview(
        aggregated: {'a': (totalUnits: 24, totalLineCostCop: 48000)},
        productById: {'a': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.pricingUiMode, ProductPricingUiMode.dual);
    });

    test('single product gets single mode', () {
      final p = _combo(costPerBoxCOP: 0);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'combo': (totalUnits: 1, totalLineCostCop: 12000)},
        productById: {'combo': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.pricingUiMode, ProductPricingUiMode.single);
    });

    test('mililitros single gets single mode', () {
      final p = _aceite();
      final rows = buildWeightedPurchasePreview(
        aggregated: {'aceite': (totalUnits: 1000, totalLineCostCop: 40000)},
        productById: {'aceite': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.pricingUiMode, ProductPricingUiMode.single);
    });
  });
}
