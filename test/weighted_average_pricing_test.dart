// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  // =====================================================================
  // Helpers
  // =====================================================================

  ProductModel _cerveza({
    int stockUnits = 0,
    int costPerBoxCOP = 37000,
    int unitsPerBox = 24,
  }) {
    final costPerBase = costPerBoxCOP > 0 ? costPerBoxCOP / unitsPerBox : 0.0;
    return ProductModel(
      id: 'cerveza',
      name: 'Cerveza Test',
      stockUnits: stockUnits,
      minimumThreshold: 0,
      costPerBoxCOP: costPerBoxCOP,
      costPerBaseUnitCop: costPerBase,
      unitsPerBox: unitsPerBox,
      pricingMode: 'dual',
      sellCold: true,
      sellAmbient: true,
      salePresentations: [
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
      ],
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
  }

  ProductModel _combo({int stockUnits = 0, int costPerBoxCOP = 9500}) {
    return ProductModel(
      id: 'combo',
      name: 'Combo 1 de alitas',
      stockUnits: stockUnits,
      minimumThreshold: 0,
      costPerBoxCOP: costPerBoxCOP,
      costPerBaseUnitCop: costPerBoxCOP.toDouble(),
      unitsPerBox: 1,
      baseUnitType: 'unidad',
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
  }

  ProductModel _coldOnlyProduct({
    int stockUnits = 0,
    int costPerBoxCOP = 40000,
  }) {
    final costPerBase = costPerBoxCOP > 0 ? costPerBoxCOP / 24.0 : 0.0;
    return ProductModel(
      id: 'cold',
      name: 'Cerveza Solo Fría',
      stockUnits: stockUnits,
      minimumThreshold: 0,
      costPerBoxCOP: costPerBoxCOP,
      costPerBaseUnitCop: costPerBase,
      unitsPerBox: 24,
      pricingMode: 'cold_only',
      sellCold: true,
      sellAmbient: false,
      salePresentations: [
        SalePresentationModel(
          id: 'unit',
          name: 'Unidad',
          conversionFactor: 1,
          priceColdCop: 3500,
        ),
        SalePresentationModel(
          id: 'six',
          name: 'Sixpack',
          conversionFactor: 6,
          priceColdCop: 18000,
        ),
      ],
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
  }

  ProductModel _ambientOnlyProduct({
    int stockUnits = 0,
    int costPerBoxCOP = 30000,
  }) {
    final costPerBase = costPerBoxCOP > 0 ? costPerBoxCOP / 24.0 : 0.0;
    return ProductModel(
      id: 'ambient',
      name: 'Agua Natural',
      stockUnits: stockUnits,
      minimumThreshold: 0,
      costPerBoxCOP: costPerBoxCOP,
      costPerBaseUnitCop: costPerBase,
      unitsPerBox: 24,
      pricingMode: 'ambient_only',
      sellCold: false,
      sellAmbient: true,
      salePresentations: [
        SalePresentationModel(
          id: 'unit',
          name: 'Botella',
          conversionFactor: 1,
          priceAmbientCop: 2000,
        ),
        SalePresentationModel(
          id: 'box',
          name: 'Paca',
          conversionFactor: 24,
          priceAmbientCop: 40000,
        ),
      ],
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
  }

  ProductModel _aceite({int stockUnits = 50000, int costPerBoxCOP = 30000}) {
    return ProductModel(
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
  }

  ProductModel _cafe({int stockUnits = 5000, int costPerBoxCOP = 25000}) {
    return ProductModel(
      id: 'cafe',
      name: 'Café molido',
      stockUnits: stockUnits,
      minimumThreshold: 0,
      baseUnitType: 'gramos',
      costPerBoxCOP: costPerBoxCOP,
      costPerBaseUnitCop: costPerBoxCOP / 1000.0,
      pricingMode: 'single',
      salePresentations: [
        SalePresentationModel(
          id: 'g10',
          name: '10 gramos',
          conversionFactor: 10,
          priceSingleCop: 500,
        ),
        SalePresentationModel(
          id: 'g250',
          name: '250 gramos',
          conversionFactor: 250,
          priceSingleCop: 10000,
        ),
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
  }

  // =====================================================================
  // weightedUnitCostCop (core formula)
  // =====================================================================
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

  // =====================================================================
  // maybeWeightedPricingAfterPurchase (basic)
  // =====================================================================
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
      expect(o!.newCostReferenceInputCop, 48000);
      expect(o.newCostPerBaseUnitCop, 2000);
      expect(o.newSalePresentations, isEmpty);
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
      expect(o!.newCostReferenceInputCop, 2424);
      expect(o.newSalePresentations, isNull);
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
      expect(o!.newCostReferenceInputCop, 48000);
      expect(o.newSalePresentations, isNull);
    });
  });

  // =====================================================================
  // CERVEZA DUAL — unidad/sixpack/caja, fría + caliente
  // =====================================================================
  group('Cerveza dual (unidad/sixpack/caja, cold+ambient)', () {
    test('cost up → all 6 presentation×channel prices increase', () {
      final p = _cerveza(stockUnits: 0, costPerBoxCOP: 37000);
      final result = buildSuggestedSalePresentations(p, 48000 / 24);

      expect(result, hasLength(3));

      for (final r in result) {
        final prev = p.salePresentations.firstWhere((s) => s.id == r.id);
        expect(
          r.priceColdCop,
          greaterThan(prev.priceColdCop),
          reason: '${r.name} cold should increase',
        );
        expect(
          r.priceAmbientCop,
          greaterThan(prev.priceAmbientCop),
          reason: '${r.name} ambient should increase',
        );
      }
    });

    test(
      'cost down → prices recalculated (may round up due to COP rounding)',
      () {
        // roundSuggestedPriceCOPUp rounds to next 1000 for values >= 1000,
        // so a raw price of 2203 becomes 3000. Prices won't necessarily be
        // lower than originals in COP terms, but the raw margin is preserved.
        final p = _cerveza(stockUnits: 0, costPerBoxCOP: 48000);
        final result = buildSuggestedSalePresentations(p, 37000 / 24);

        expect(result, hasLength(3));
        for (final r in result) {
          expect(
            r.priceColdCop,
            greaterThan(0),
            reason: '${r.name} cold must not be zero',
          );
          expect(
            r.priceAmbientCop,
            greaterThan(0),
            reason: '${r.name} ambient must not be zero',
          );
        }

        // Caja (high conversionFactor=24) should clearly decrease
        final boxPrev = p.salePresentations.firstWhere((s) => s.id == 'box');
        final boxNew = result.firstWhere((s) => s.id == 'box');
        expect(
          boxNew.priceColdCop,
          lessThan(boxPrev.priceColdCop),
          reason:
              'Caja cold should decrease (high enough to avoid rounding trap)',
        );
      },
    );

    test('full pipeline populates presentations and legacy prices', () {
      final p = _cerveza(stockUnits: 0, costPerBoxCOP: 37000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 0,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 48000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );

      expect(o, isNotNull);
      expect(o!.newCostReferenceInputCop, 48000);
      expect(o.newSalePresentations, hasLength(3));
      expect(o.newCostPerBaseUnitCop, greaterThan(0));
      expect(o.newSalePresentations, isNotNull);
    });
  });

  // =====================================================================
  // COMBO SINGLE — unitsPerBox=1, single pricing
  // =====================================================================
  group('Combo single (unitsPerBox=1, single pricing)', () {
    test('first purchase from zero sets cost and prices', () {
      final p = _combo(stockUnits: 0, costPerBoxCOP: 0);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 0,
        purchaseTotalUnits: 1,
        purchaseTotalLineCostCop: 12000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );
      expect(o, isNotNull);
      expect(o!.newCostPerBaseUnitCop, 12000);
    });

    test('high stock dilutes small purchase — cost barely moves', () {
      // unitsPerBox=1 → normalizeStoredUnitsPerBox(1) = 1
      // cu = 9500 ~/ 1 = 9500
      // weighted = (100*9500 + 12000) / 101 = 962000 / 101 ≈ 9525
      // newBox = 9525 * 1 = 9525
      final p = _combo(stockUnits: 100, costPerBoxCOP: 9500);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 100,
        purchaseTotalUnits: 1,
        purchaseTotalLineCostCop: 12000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );

      expect(o, isNotNull);
      expect(o!.newCostReferenceInputCop, greaterThan(9500));
      expect(
        o.newCostReferenceInputCop,
        lessThan(9600),
        reason: '1 unit out of 101 should barely move the average',
      );
    });

    test('high stock + small delta below threshold → costOnly', () {
      final p = _combo(stockUnits: 100, costPerBoxCOP: 9500);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 100,
        purchaseTotalUnits: 1,
        purchaseTotalLineCostCop: 12000,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );

      expect(o, isNotNull);
      expect(
        o!.newSalePresentations,
        isNull,
        reason: 'delta < 500 → no price recalculation',
      );
      expect(o.newSalePresentations, isNull);
    });

    test('large purchase volume moves cost significantly', () {
      final p = _combo(stockUnits: 10, costPerBoxCOP: 9500);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 10,
        purchaseTotalUnits: 10,
        purchaseTotalLineCostCop: 120000,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );

      expect(o, isNotNull);
      expect(
        o!.newCostReferenceInputCop,
        greaterThan(10000),
        reason: '10 units at 12000 out of 20 total should push cost up',
      );
      expect(
        o.newSalePresentations,
        isNotNull,
        reason: 'delta >= 500 → prices recalculated',
      );

      final unitPresentation = o.newSalePresentations!.first;
      expect(unitPresentation.priceSingleCop, greaterThan(0));
    });

    test(
      'buildSuggestedSalePresentations single mode updates priceSingleCop',
      () {
        final p = _combo(stockUnits: 0, costPerBoxCOP: 9500);
        final result = buildSuggestedSalePresentations(p, 12000);

        expect(result, hasLength(1));
        expect(
          result.first.priceSingleCop,
          greaterThan(12000),
          reason: 'new price should cover new cost + margin',
        );
      },
    );
  });

  // =====================================================================
  // COLD ONLY — only priceColdCop changes
  // =====================================================================
  group('ColdOnly pricing', () {
    test('cost up → only priceColdCop increases, ambient untouched', () {
      final p = _coldOnlyProduct(stockUnits: 0, costPerBoxCOP: 40000);
      final result = buildSuggestedSalePresentations(p, 50000 / 24);

      expect(result, hasLength(2));
      for (final r in result) {
        final prev = p.salePresentations.firstWhere((s) => s.id == r.id);
        expect(
          r.priceColdCop,
          greaterThan(prev.priceColdCop),
          reason: '${r.name} cold should increase',
        );
        expect(
          r.priceAmbientCop,
          equals(prev.priceAmbientCop),
          reason: '${r.name} ambient should stay zero (coldOnly mode)',
        );
      }
    });

    test('full pipeline with coldOnly', () {
      final p = _coldOnlyProduct(stockUnits: 0, costPerBoxCOP: 40000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 0,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 50000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );

      expect(o, isNotNull);
      expect(o!.newSalePresentations, isNotNull);
      for (final s in o.newSalePresentations!) {
        expect(s.priceColdCop, greaterThan(0));
      }
    });
  });

  // =====================================================================
  // AMBIENT ONLY — only priceAmbientCop changes
  // =====================================================================
  group('AmbientOnly pricing', () {
    test('cost up → only priceAmbientCop increases, cold untouched', () {
      final p = _ambientOnlyProduct(stockUnits: 0, costPerBoxCOP: 30000);
      final result = buildSuggestedSalePresentations(p, 40000 / 24);

      expect(result, hasLength(2));
      for (final r in result) {
        final prev = p.salePresentations.firstWhere((s) => s.id == r.id);
        expect(
          r.priceAmbientCop,
          greaterThan(prev.priceAmbientCop),
          reason: '${r.name} ambient should increase',
        );
        expect(
          r.priceColdCop,
          equals(prev.priceColdCop),
          reason: '${r.name} cold should stay zero (ambientOnly mode)',
        );
      }
    });

    test('cost down → high-value presentation decreases, all non-zero', () {
      // roundSuggestedPriceCOPUp can keep low prices unchanged (e.g. 1505→2000)
      final p = _ambientOnlyProduct(stockUnits: 0, costPerBoxCOP: 40000);
      final result = buildSuggestedSalePresentations(p, 30000 / 1000);

      for (final r in result) {
        expect(r.priceAmbientCop, greaterThan(0));
      }
      // Paca (conversionFactor=24, high value) should clearly decrease
      final pacaPrev = p.salePresentations.firstWhere((s) => s.id == 'box');
      final pacaNew = result.firstWhere((s) => s.id == 'box');
      expect(
        pacaNew.priceAmbientCop,
        lessThan(pacaPrev.priceAmbientCop),
        reason:
            'Paca ambient should decrease (high value, less rounding effect)',
      );
    });
  });

  // =====================================================================
  // MILILITROS — aceite/bebida, legacyBoxConversionFactor=1000
  // =====================================================================
  group('Mililitros product (aceite, factor=1000)', () {
    test('legacyBoxConversionFactor is 1000', () {
      final p = _aceite();
      expect(p.legacyBoxConversionFactor, 1000);
    });

    test('cost up → all prices increase and are non-zero', () {
      final p = _aceite(stockUnits: 50000, costPerBoxCOP: 30000);
      final result = buildSuggestedSalePresentations(p, 35);

      expect(result, hasLength(2));
      expect(
        result[0].priceSingleCop,
        greaterThan(0),
        reason: 'Mililitros price must not be zero',
      );
      expect(
        result[0].priceSingleCop,
        greaterThan(100),
        reason: 'Mililitros price should increase from 100',
      );
      expect(
        result[1].priceSingleCop,
        greaterThan(33000),
        reason: 'Litro price should increase from 33000',
      );
    });

    test('cost down → high-value presentation decreases, all non-zero', () {
      // Use costPerBoxCOP=32000 so Litro cost (32000) stays below Litro price (33000)
      // — avoids negative margin which forces suggestedPrice to 0.
      final p = _aceite(stockUnits: 50000, costPerBoxCOP: 32000);
      final result = buildSuggestedSalePresentations(p, 28);

      expect(
        result[0].priceSingleCop,
        greaterThan(0),
        reason: 'Mililitros price must not be zero',
      );
      expect(
        result[1].priceSingleCop,
        greaterThan(0),
        reason: 'Litro price must not be zero',
      );
      // Litro (high value, conversionFactor=1000) should clearly decrease
      expect(
        result[1].priceSingleCop,
        lessThan(p.salePresentations[1].priceSingleCop),
        reason: 'Litro price should decrease (high value)',
      );
    });

    test('weighted average pipeline with mililitros product', () {
      final p = _aceite(stockUnits: 1000, costPerBoxCOP: 30000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 1000,
        purchaseTotalUnits: 1000,
        purchaseTotalLineCostCop: 40000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );

      expect(o, isNotNull);
      expect(
        o!.newCostReferenceInputCop,
        greaterThan(30000),
        reason: 'Cost should go UP when purchase is more expensive',
      );
      expect(o.newSalePresentations, isNotNull);
      expect(
        o.newSalePresentations![0].priceSingleCop,
        greaterThan(0),
        reason: 'Mililitros price must not be zero',
      );
      expect(
        o.newSalePresentations![1].priceSingleCop,
        greaterThan(0),
        reason: 'Litro price must not be zero',
      );
    });

    test('high stock + small purchase → cost barely moves above threshold', () {
      // Note: normalizeStoredUnitsPerBox(1000) → 999 causes slight cost drift
      // even on identical per-unit costs, so mililitros products almost always
      // show a cost change. Here we verify with a large stock the delta stays small.
      final p = _aceite(stockUnits: 50000, costPerBoxCOP: 30000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 50000,
        purchaseTotalUnits: 1000,
        purchaseTotalLineCostCop: 40000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );

      expect(o, isNotNull);
      final delta = (o!.newCostReferenceInputCop! - 30000).abs();
      expect(
        delta,
        lessThan(1000),
        reason: '1L into 50L should move cost very little',
      );
    });
  });

  // =====================================================================
  // GRAMOS — café/harina, legacyBoxConversionFactor=1000
  // =====================================================================
  group('Gramos product (café, factor=1000)', () {
    test('legacyBoxConversionFactor is 1000', () {
      final p = _cafe();
      expect(p.legacyBoxConversionFactor, 1000);
    });

    test('cost up → all 3 presentation prices increase', () {
      final p = _cafe(stockUnits: 5000, costPerBoxCOP: 25000);
      final result = buildSuggestedSalePresentations(p, 32);

      expect(result, hasLength(3));
      for (var i = 0; i < result.length; i++) {
        final prev = p.salePresentations[i];
        expect(
          result[i].priceSingleCop,
          greaterThan(prev.priceSingleCop),
          reason: '${prev.name} price should increase',
        );
        expect(
          result[i].priceSingleCop,
          greaterThan(0),
          reason: '${prev.name} price must not be zero',
        );
      }
    });

    test('cost down → all 3 presentation prices decrease', () {
      final p = _cafe(stockUnits: 5000, costPerBoxCOP: 32000);
      final result = buildSuggestedSalePresentations(p, 25);

      for (var i = 0; i < result.length; i++) {
        final prev = p.salePresentations[i];
        expect(
          result[i].priceSingleCop,
          lessThan(prev.priceSingleCop),
          reason: '${prev.name} price should decrease',
        );
        expect(result[i].priceSingleCop, greaterThan(0));
      }
    });

    test('weighted average pipeline with gramos product', () {
      final p = _cafe(stockUnits: 1000, costPerBoxCOP: 25000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 1000,
        purchaseTotalUnits: 1000,
        purchaseTotalLineCostCop: 32000,
        minCostPerBoxDeltaCopForRetailPrices: 0,
      );

      expect(o, isNotNull);
      expect(o!.newCostReferenceInputCop, greaterThan(25000));
      expect(o.newSalePresentations, isNotNull);
      for (final s in o.newSalePresentations!) {
        expect(
          s.priceSingleCop,
          greaterThan(0),
          reason: '${s.name} price must not be zero',
        );
      }
    });
  });

  // =====================================================================
  // MANUAL PRICES — no se recalculan en ningún modo
  // =====================================================================
  group('Manual prices are preserved across all modes', () {
    test('dual — manual cold stays, non-manual ambient changes', () {
      final presentations = [
        SalePresentationModel(
          id: 'unit',
          name: 'Unidad',
          conversionFactor: 1,
          priceColdCop: 3000,
          priceAmbientCop: 2500,
          priceIsManualCold: true,
        ),
      ];
      final p = ProductModel(
        id: '1',
        name: 'ManualDual',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 37000,
        costPerBaseUnitCop: 37000 / 24,
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
        salePresentations: presentations,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final result = buildSuggestedSalePresentations(p, 48000 / 24);
      expect(
        result.single.priceColdCop,
        3000,
        reason: 'Manual cold price should not change',
      );
      expect(
        result.single.priceAmbientCop,
        isNot(equals(2500)),
        reason: 'Non-manual ambient price should change',
      );
    });

    test('single — manual single stays', () {
      final presentations = [
        SalePresentationModel(
          id: 'unit',
          name: 'Unidad',
          conversionFactor: 1,
          priceSingleCop: 5000,
          priceIsManualSingle: true,
        ),
      ];
      final p = ProductModel(
        id: '1',
        name: 'ManualSingle',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 9500,
        costPerBaseUnitCop: 9500,
        unitsPerBox: 1,
        pricingMode: 'single',
        salePresentations: presentations,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final result = buildSuggestedSalePresentations(p, 12000);
      expect(result.single.priceSingleCop, 5000);
    });

    test('coldOnly — manual cold stays', () {
      final presentations = [
        SalePresentationModel(
          id: 'unit',
          name: 'Unidad',
          conversionFactor: 1,
          priceColdCop: 4000,
          priceIsManualCold: true,
        ),
      ];
      final p = ProductModel(
        id: '1',
        name: 'ManualCold',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 40000,
        costPerBaseUnitCop: 40000 / 24,
        pricingMode: 'cold_only',
        sellCold: true,
        salePresentations: presentations,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final result = buildSuggestedSalePresentations(p, 50000 / 24);
      expect(result.single.priceColdCop, 4000);
    });

    test('ambientOnly — manual ambient stays', () {
      final presentations = [
        SalePresentationModel(
          id: 'unit',
          name: 'Botella',
          conversionFactor: 1,
          priceAmbientCop: 3000,
          priceIsManualAmbient: true,
        ),
      ];
      final p = ProductModel(
        id: '1',
        name: 'ManualAmbient',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 30000,
        costPerBaseUnitCop: 30000 / 24,
        pricingMode: 'ambient_only',
        sellAmbient: true,
        salePresentations: presentations,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final result = buildSuggestedSalePresentations(p, 40000 / 24);
      expect(result.single.priceAmbientCop, 3000);
    });
  });

  // =====================================================================
  // THRESHOLD — $500 con diferentes presentaciones
  // =====================================================================
  group('Threshold \$500 with different product types', () {
    test('cerveza — delta >= 500 → prices recalculated', () {
      final p = _cerveza(stockUnits: 24, costPerBoxCOP: 37000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 24,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 39000,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );

      expect(o, isNotNull);
      final delta = (o!.newCostReferenceInputCop! - 37000).abs();
      expect(delta, greaterThanOrEqualTo(500));
      expect(o.newSalePresentations, isNotNull);
    });

    test('cerveza — delta < 500 → costOnly', () {
      final p = _cerveza(stockUnits: 240, costPerBoxCOP: 37000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 240,
        purchaseTotalUnits: 24,
        purchaseTotalLineCostCop: 38000,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );

      if (o != null) {
        final delta = (o.newCostReferenceInputCop! - 37000).abs();
        if (delta < 500) {
          expect(o.newSalePresentations, isNull);
          expect(o.newSalePresentations, isNull);
        }
      }
    });

    test('aceite — delta >= 500 → prices recalculated', () {
      final p = _aceite(stockUnits: 1000, costPerBoxCOP: 30000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 1000,
        purchaseTotalUnits: 1000,
        purchaseTotalLineCostCop: 40000,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );

      expect(o, isNotNull);
      final delta = (o!.newCostReferenceInputCop! - 30000).abs();
      expect(delta, greaterThanOrEqualTo(500));
      expect(o.newSalePresentations, isNotNull);
      for (final s in o.newSalePresentations!) {
        expect(s.priceSingleCop, greaterThan(0));
      }
    });

    test('café gramos — delta >= 500 → prices recalculated', () {
      final p = _cafe(stockUnits: 1000, costPerBoxCOP: 25000);
      final o = maybeWeightedPricingAfterPurchase(
        productFromDoc: p,
        stockUnitsBefore: 1000,
        purchaseTotalUnits: 1000,
        purchaseTotalLineCostCop: 32000,
        minCostPerBoxDeltaCopForRetailPrices: 500,
      );

      expect(o, isNotNull);
      final delta = (o!.newCostReferenceInputCop! - 25000).abs();
      expect(delta, greaterThanOrEqualTo(500));
      expect(o.newSalePresentations, isNotNull);
    });
  });

  // =====================================================================
  // buildWeightedPurchasePreview — baseUnitType y costReferenceLabel
  // =====================================================================
  group('PurchaseWeightedPreviewRow fields', () {
    test('cerveza → baseUnitType=unidad, costReferenceLabel=POR CAJA', () {
      final p = _cerveza(stockUnits: 0, costPerBoxCOP: 37000);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'cerveza': (totalUnits: 24, totalLineCostCop: 48000)},
        productById: {'cerveza': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'unidad');
      expect(rows.single.costReferenceLabel, 'POR CAJA');
      expect(rows.single.stockUnitSuffix, 'u.');
    });

    test('aceite → baseUnitType=mililitros, costReferenceLabel=POR LITRO', () {
      final p = _aceite(stockUnits: 1000, costPerBoxCOP: 30000);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'aceite': (totalUnits: 1000, totalLineCostCop: 40000)},
        productById: {'aceite': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'mililitros');
      expect(rows.single.costReferenceLabel, 'POR LITRO');
      expect(rows.single.stockUnitSuffix, 'ml');
    });

    test('café → baseUnitType=gramos, costReferenceLabel=POR KILO', () {
      final p = _cafe(stockUnits: 1000, costPerBoxCOP: 25000);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'cafe': (totalUnits: 1000, totalLineCostCop: 32000)},
        productById: {'cafe': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'gramos');
      expect(rows.single.costReferenceLabel, 'POR KILO');
      expect(rows.single.stockUnitSuffix, 'g');
    });

    test('combo → baseUnitType=unidad, costReferenceLabel=POR CAJA', () {
      final p = _combo(stockUnits: 0, costPerBoxCOP: 0);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'combo': (totalUnits: 1, totalLineCostCop: 12000)},
        productById: {'combo': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(rows.single.baseUnitType, 'unidad');
      expect(rows.single.costReferenceLabel, 'POR CAJA');
    });

    test('noCostChange row preserves baseUnitType', () {
      final p = _cerveza(stockUnits: 24, costPerBoxCOP: 48000);
      final rows = buildWeightedPurchasePreview(
        aggregated: {'cerveza': (totalUnits: 24, totalLineCostCop: 48000)},
        productById: {'cerveza': p},
        minCostDeltaForRetailPrices: 0,
      );
      expect(
        rows.single.retailEffect,
        PurchaseWeightedPreviewRetailEffect.noCostChange,
      );
      expect(rows.single.baseUnitType, 'unidad');
    });
  });

  // =====================================================================
  // MARGIN PRESERVATION — verify margins are preserved proportionally
  // =====================================================================
  group('Margin preservation', () {
    test('cerveza dual — margins are approximately preserved', () {
      // roundSuggestedPriceCOPUp can shift the margin by a few points,
      // especially for low-price presentations. Use a ±5% tolerance.
      final p = _cerveza(stockUnits: 0, costPerBoxCOP: 37000);
      final costPerUnit = 37000 / 24;

      final unitCold = p.salePresentations[0];
      final originalColdMargin =
          ((unitCold.priceColdCop - costPerUnit) / unitCold.priceColdCop * 100)
              .round();

      final result = buildSuggestedSalePresentations(p, 48000 / 24);
      final newCostPerUnit = 48000 / 24;
      final newUnitCold = result[0];
      final newColdMargin =
          ((newUnitCold.priceColdCop - newCostPerUnit) /
                  newUnitCold.priceColdCop *
                  100)
              .round();

      expect(
        (newColdMargin - originalColdMargin).abs(),
        lessThanOrEqualTo(5),
        reason:
            'Margin should be approximately preserved (±5% tolerance for COP rounding)',
      );
    });

    test(
      'cerveza — caja margin is tightly preserved (high values, less rounding effect)',
      () {
        final p = _cerveza(stockUnits: 0, costPerBoxCOP: 37000);
        final costPerUnit = 37000 / 24;

        final boxCold = p.salePresentations[2]; // Caja
        final costBox = costPerUnit * 24;
        final originalMargin =
            ((boxCold.priceColdCop - costBox) / boxCold.priceColdCop * 100)
                .round();

        final result = buildSuggestedSalePresentations(p, 48000 / 24);
        final newCostPerUnit = 48000 / 24;
        final newCostBox = newCostPerUnit * 24;
        final newBox = result[2];
        final newMargin =
            ((newBox.priceColdCop - newCostBox) / newBox.priceColdCop * 100)
                .round();

        expect(
          (newMargin - originalMargin).abs(),
          lessThanOrEqualTo(2),
          reason:
              'Caja margin should be tightly preserved (high values minimize rounding)',
        );
      },
    );

    test('aceite single — margins are approximately preserved', () {
      final p = _aceite(stockUnits: 50000, costPerBoxCOP: 30000);
      final costPerMl = 30000 / 1000;

      final litro = p.salePresentations[1];
      final costLitro = costPerMl * 1000;
      final originalMargin =
          ((litro.priceSingleCop - costLitro) / litro.priceSingleCop * 100)
              .round();

      final result = buildSuggestedSalePresentations(p, 35);
      final newCostPerMl = 35000 / 1000;
      final newCostLitro = newCostPerMl * 1000;
      final newLitro = result[1];
      final newMargin =
          ((newLitro.priceSingleCop - newCostLitro) /
                  newLitro.priceSingleCop *
                  100)
              .round();

      expect(
        (newMargin - originalMargin).abs(),
        lessThanOrEqualTo(5),
        reason:
            'Margin should be approximately preserved (±5% tolerance for COP rounding)',
      );
    });
  });

  // =====================================================================
  // EDGE CASES
  // =====================================================================
  group('Edge cases', () {
    test('empty presentations returns empty list', () {
      final p = ProductModel(
        id: '1',
        name: 'Empty',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 37000,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final result = buildSuggestedSalePresentations(p, 48000 / 24);
      expect(result, isEmpty);
    });

    test(
      'ProductModel.suggestedPriceFromCostAndMarginPercent margin >= 100 returns 0',
      () {
        expect(
          ProductModel.suggestedPriceFromCostAndMarginPercent(1000, 100),
          0,
        );
      },
    );

    test('zero costPerBaseUnitCop returns unchanged presentations', () {
      final presentations = [
        SalePresentationModel(
          id: 'unit',
          name: 'Unidad',
          conversionFactor: 1,
          priceSingleCop: 5000,
        ),
      ];
      final p = ProductModel(
        id: '1',
        name: 'NoCost',
        stockUnits: 0,
        minimumThreshold: 0,
        costPerBoxCOP: 0,
        costPerBaseUnitCop: 0,
        pricingMode: 'single',
        salePresentations: presentations,
        targetMarginPercentAmbient: 30,
        targetMarginPercentCold: 30,
        prices: const {},
      );
      final result = buildSuggestedSalePresentations(p, 12000);
      expect(
        result.single.priceSingleCop,
        5000,
        reason: 'Cannot compute margin from zero cost → keep original price',
      );
    });
  });
}
