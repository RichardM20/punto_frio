import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/utils/products/cart_line_quantity_utils.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';

void main() {
  test('presentación Litro: cantidad en L y precio por litro', () {
    final line = CartItemModel(
      product: ProductModel(
        id: 'oil',
        name: 'Aceite vegetal',
        stockUnits: 5000,
        minimumThreshold: 0,
        baseUnitType: kBaseUnitMililitros,
        pricingMode: 'single',
        prices: const {},
      ),
      unitType: UnitType.unit,
      temperature: Temperature.cold,
      quantity: 1,
      salePresentationId: 'litro',
      presentationDisplayName: 'Litro',
      presentationConversionFactor: 1000,
      unitPriceCop: 38000,
    );
    expect(cartQuantityUsesBaseUnits(line), isFalse);
    expect(cartQuantityFieldSuffix(line), 'L');
    expect(cartLineSubtotalCop(line), 38000);
    expect(cartLineUnitsToDeduct(line), 1000);
    expect(cartLineUnitPriceHint(line), '38000 COP / L');
  });

  test('presentación Mililitros factor 1: cantidad en ml', () {
    final line = CartItemModel(
      product: ProductModel(
        id: 'oil',
        name: 'Aceite',
        stockUnits: 5000,
        minimumThreshold: 0,
        baseUnitType: kBaseUnitMililitros,
        pricingMode: 'single',
        prices: const {},
      ),
      unitType: UnitType.unit,
      temperature: Temperature.cold,
      quantity: 150,
      salePresentationId: 'ml',
      presentationDisplayName: 'Mililitros',
      presentationConversionFactor: 1,
      unitPriceCop: 50,
    );
    expect(cartQuantityUsesBaseUnits(line), isTrue);
    expect(cartQuantityFieldSuffix(line), 'ml');
    expect(cartLineSubtotalCop(line), 7500);
    expect(cartLineUnitsToDeduct(line), 150);
    expect(cartLineUnitPriceHint(line), '50 COP / ml');
  });

  test('presentación unidad (base unidad) usa precio × cantidad', () {
    final line = CartItemModel(
      product: ProductModel(
        id: 'x',
        name: 'X',
        stockUnits: 10,
        minimumThreshold: 0,
        baseUnitType: kBaseUnitUnidad,
        pricingMode: 'single',
        prices: const {},
      ),
      unitType: UnitType.unit,
      temperature: Temperature.cold,
      quantity: 2,
      salePresentationId: 'u',
      presentationDisplayName: 'Unidad',
      presentationConversionFactor: 1,
      unitPriceCop: 3500,
    );
    expect(cartLineSubtotalCop(line), 7000);
    expect(cartLineUnitsToDeduct(line), 2);
  });
}
