import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/products/configurable_purchase_line_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/cart_line_quantity_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

void main() {
  test('purchasePresentationPicks incluye todas las presentaciones', () {
    final product = ProductModel(
      id: 'p1',
      name: 'Aceite',
      stockUnits: 100,
      minimumThreshold: 0,
      pricingMode: 'single',
      salePresentations: [
        SalePresentationModel(
          id: 'ml',
          name: 'Mililitros',
          conversionFactor: 1,
          priceSingleCop: 50,
        ),
        SalePresentationModel(
          id: 'l',
          name: 'Litro',
          conversionFactor: 1000,
          priceSingleCop: 45000,
        ),
      ],
      prices: {},
    );
    expect(purchasePresentationPicks(product).length, 2);
  });

  test('cartLineUnitsToDeduct en compra configurable ml', () {
    final line = CartItemModel(
      product: ProductModel(
        id: 'p1',
        name: 'Aceite',
        stockUnits: 0,
        minimumThreshold: 0,
        baseUnitType: 'mililitros',
        pricingMode: 'single',
        prices: {},
      ),
      unitType: UnitType.unit,
      temperature: Temperature.ambient,
      quantity: 500,
      cost: 10000,
      salePresentationId: 'ml',
      presentationDisplayName: 'Mililitros',
      presentationConversionFactor: 1,
    );
    expect(cartLineUnitsToDeduct(line), 500);
  });
}
