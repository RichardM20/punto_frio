import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';

/// Una línea de fiado antes de persistir en [collectionNameDebtLines].
class CreateDebtLineInput {
  /// Define producto, presentación, cantidad y precio pactado por unidad de presentación (COP).
  CreateDebtLineInput({
    required this.product,
    required this.unitType,
    required this.temperature,
    required this.quantity,
    required this.unitPriceCop,
  });

  final ProductModel product;
  final UnitType unitType;
  final Temperature temperature;
  final int quantity;
  final int unitPriceCop;

  /// Unidades físicas a descontar de inventario.
  int get unitsToDeduct => quantity * product.unitsPerPresentation(unitType);

  /// Subtotal pactado de la línea (COP).
  int get lineTotalCop => unitPriceCop * quantity;

  /// Ítem de carrito para [StockMovementService.validateItems] / agregación por producto.
  ///
  /// Clona [product] y fija en [prices] la clave `presentación_temperatura` con [unitPriceCop]
  /// para que el subtotal del carrito coincida con el pactado en fiado.
  CartItemModel toCartItemForStockValidation() {
    final priceKey = '${unitType.value}_${temperature.value}';
    final prices = Map<String, int>.from(product.prices);
    prices[priceKey] = unitPriceCop;
    final adjusted = ProductModel(
      id: product.id,
      name: product.name,
      stockUnits: product.stockUnits,
      imageUrl: product.imageUrl,
      minimumThreshold: product.minimumThreshold,
      unitsPerBox: product.unitsPerBox,
      costPerBoxCOP: product.costPerBoxCOP,
      targetMarginPercentAmbient: product.targetMarginPercentAmbient,
      targetMarginPercentCold: product.targetMarginPercentCold,
      prices: prices,
    );
    return CartItemModel(
      product: adjusted,
      unitType: unitType,
      temperature: temperature,
      quantity: quantity,
    );
  }
}
