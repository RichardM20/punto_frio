import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/products/configurable_sale_line_utils.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

ProductModel _configurableProduct({
  required String pricingMode,
  bool sellCold = false,
  bool sellAmbient = false,
}) {
  return ProductModel(
    id: 'p1',
    name: 'Test',
    stockUnits: 100,
    minimumThreshold: 0,
    pricingMode: pricingMode,
    sellCold: sellCold,
    sellAmbient: sellAmbient,
    costPerBaseUnitCop: 1000,
    salePresentations: [
      SalePresentationModel(
        id: 'pres_u',
        name: 'Unidad',
        conversionFactor: 1,
        priceSingleCop: 2000,
        priceColdCop: 2200,
        priceAmbientCop: 2100,
      ),
      SalePresentationModel(
        id: 'pres_6',
        name: 'Sixpack',
        conversionFactor: 6,
        priceSingleCop: 10000,
        priceColdCop: 11000,
        priceAmbientCop: 10500,
      ),
    ],
    prices: const {},
  );
}

void main() {
  group('isConfigurableSaleProduct', () {
    test('true con pricing_mode y presentaciones', () {
      final p = _configurableProduct(pricingMode: 'single');
      expect(isConfigurableSaleProduct(p), isTrue);
    });

    test('false sin presentaciones', () {
      final p = ProductModel(
        id: 'l',
        name: 'Legacy',
        stockUnits: 1,
        minimumThreshold: 0,
        pricingMode: 'single',
        prices: const {},
      );
      expect(isConfigurableSaleProduct(p), isFalse);
    });
  });

  group('saleLineNeedsTemperatureStep', () {
    test('dual requiere paso', () {
      final p = _configurableProduct(
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      );
      expect(saleLineNeedsTemperatureStep(p), isTrue);
    });

    test('single omite paso', () {
      expect(saleLineNeedsTemperatureStep(_configurableProduct(pricingMode: 'single')), isFalse);
    });
  });

  group('salePresentationPicks', () {
    test('single usa price_single_cop', () {
      final p = _configurableProduct(pricingMode: 'single');
      final picks = salePresentationPicks(
        product: p,
        temperature: Temperature.cold,
      );
      expect(picks.length, 2);
      expect(picks.first.priceCop, 2000);
    });

    test('dual fría usa price_cold_cop', () {
      final p = _configurableProduct(
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      );
      final picks = salePresentationPicks(
        product: p,
        temperature: Temperature.cold,
      );
      expect(picks.first.priceCop, 2200);
    });
  });

  group('soleSalePresentationPick', () {
    test('devuelve pick si hay exactamente una presentación con precio', () {
      final p = ProductModel(
        id: 'x',
        name: 'Solo',
        stockUnits: 1,
        minimumThreshold: 0,
        pricingMode: 'single',
        salePresentations: [
          SalePresentationModel(
            id: 'only',
            name: 'Bolsa',
            conversionFactor: 1,
            priceSingleCop: 5000,
          ),
        ],
        prices: const {},
      );
      final sole = soleSalePresentationPick(
        product: p,
        temperature: Temperature.cold,
      );
      expect(sole?.id, 'only');
      expect(sole?.priceCop, 5000);
    });

    test('null si hay más de una presentación', () {
      final p = _configurableProduct(pricingMode: 'single');
      expect(
        soleSalePresentationPick(
          product: p,
          temperature: Temperature.cold,
        ),
        isNull,
      );
    });
  });

  group('resolveQuickSaleLineAdd', () {
    test('con una presentación', () {
      final p = ProductModel(
        id: 'x',
        name: 'Solo',
        stockUnits: 1,
        minimumThreshold: 0,
        pricingMode: 'single',
        salePresentations: [
          SalePresentationModel(
            id: 'only',
            name: 'Bolsa',
            conversionFactor: 2,
            priceSingleCop: 4000,
          ),
        ],
        prices: const {},
      );
      final add = resolveQuickSaleLineAdd(
        product: p,
        selectedOnSalesGrid: Temperature.cold,
      );
      expect(add, isNotNull);
      expect(add!.salePresentationId, 'only');
      expect(add.unitPriceCop, 4000);
      expect(add.presentationConversionFactor, 2);
    });

    test('null si hay varias presentaciones', () {
      expect(
        resolveQuickSaleLineAdd(
          product: _configurableProduct(pricingMode: 'single'),
          selectedOnSalesGrid: Temperature.cold,
        ),
        isNull,
      );
    });

    test('null si no hay presentaciones', () {
      final p = ProductModel(
        id: 'l',
        name: 'L',
        stockUnits: 10,
        minimumThreshold: 0,
        prices: {'unit_fria': 3000},
      );
      final add = resolveQuickSaleLineAdd(
        product: p,
        selectedOnSalesGrid: Temperature.cold,
      );
      expect(add, isNull);
    });
  });

  group('resolveQuickSaleLineAddForPresentation', () {
    test('con varias presentaciones usa la indicada por presentationId', () {
      final p = _configurableProduct(pricingMode: 'single');
      final add = resolveQuickSaleLineAddForPresentation(
        product: p,
        presentationId: 'pres_u',
        selectedOnSalesGrid: Temperature.cold,
      );
      expect(add, isNotNull);
      expect(add!.salePresentationId, 'pres_u');
      expect(add.presentationDisplayName, 'Unidad');
    });

    test('agrega si hay una sola presentación vendible', () {
      final p = ProductModel(
        id: 'x',
        name: 'Solo',
        stockUnits: 1,
        minimumThreshold: 0,
        pricingMode: 'single',
        salePresentations: [
          SalePresentationModel(
            id: 'only',
            name: 'Bolsa',
            conversionFactor: 1,
            priceSingleCop: 4000,
          ),
        ],
        prices: const {},
      );
      final add = resolveQuickSaleLineAddForPresentation(
        product: p,
        presentationId: 'only',
        selectedOnSalesGrid: Temperature.cold,
      );
      expect(add, isNotNull);
      expect(add!.salePresentationId, 'only');
    });

    test('dual con knownTemperature agrega sin paso de temperatura', () {
      final p = _configurableProduct(
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      );
      final withoutKnown = resolveQuickSaleLineAddForPresentation(
        product: p,
        presentationId: 'pres_u',
        selectedOnSalesGrid: Temperature.cold,
      );
      expect(withoutKnown, isNull);

      final add = resolveQuickSaleLineAddForPresentation(
        product: p,
        presentationId: 'pres_u',
        selectedOnSalesGrid: Temperature.cold,
        knownTemperature: Temperature.ambient,
      );
      expect(add, isNotNull);
      expect(add!.temperature, Temperature.ambient);
      expect(add.unitPriceCop, 2100);
    });
  });
}
