import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/products/presentation_pricing_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/presentation_sheet_pricing_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

void main() {
  group('conversionFactorFromFieldText', () {
    test('vacío o inválido devuelve 1', () {
      expect(conversionFactorFromFieldText(''), 1);
      expect(conversionFactorFromFieldText('abc'), 1);
    });
    test('parsea entero positivo', () {
      expect(conversionFactorFromFieldText('  6  '), 6);
    });
  });

  group('marginPercentsFromSalePrices', () {
    test('precio manual actualiza margen % en modo dual', () {
      const input = PresentationSheetPricingValues(
        marginColdPercent: 12,
        marginAmbientPercent: 8,
        priceColdCop: 2000,
        priceAmbientCop: 1800,
      );
      const cost = 1542;
      final out = marginPercentsFromSalePrices(
        mode: ProductPricingUiMode.dual,
        costPresentationCop: cost,
        input: input,
      );
      expect(out.marginColdPercent, 23);
      expect(out.marginAmbientPercent, 14);
      expect(out.priceColdCop, 2000);
    });
  });

  group('suggestedPricesFromMarginPercents', () {
    test('margen % actualiza precio sugerido', () {
      const cost = 800;
      const margin = 20;
      const input = PresentationSheetPricingValues(
        marginColdPercent: margin,
        priceColdCop: 0,
      );
      final out = suggestedPricesFromMarginPercents(
        mode: ProductPricingUiMode.coldOnly,
        costPresentationCop: cost,
        input: input,
      );
      expect(
        out.priceColdCop,
        suggestedSalePriceCop(costPresentationCop: cost, marginPercent: margin),
      );
      expect(out.marginColdPercent, margin);
    });
  });

  group('presentationSheetPricingFromPresentation', () {
    test('carga precios y márgenes al editar', () {
      final p = SalePresentationModel(
        id: 'x',
        name: 'Sixpack',
        conversionFactor: 6,
        priceColdCop: 2000,
        priceAmbientCop: 1800,
      );
      final v = presentationSheetPricingFromPresentation(
        presentation: p,
        mode: ProductPricingUiMode.dual,
        costPresentationCop: 1542,
      );
      expect(v.priceColdCop, 2000);
      expect(v.marginColdPercent, 23);
      expect(v.priceAmbientCop, 1800);
      expect(v.marginAmbientPercent, 14);
    });
  });
}
