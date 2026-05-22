import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Línea con presentación configurable (venta o compra).
bool cartLineUsesConfigurablePresentation(CartItemModel item) {
  final id = item.salePresentationId;
  return id != null &&
      id.isNotEmpty &&
      item.presentationConversionFactor != null;
}

/// Cantidad en **unidad base** (ml, g) solo si la presentación equivale a 1 unidad base.
///
/// Ej.: presentación «Mililitros» con factor 1 → se vende por ml (150 ml).
/// Presentación «Litro» con factor 1000 → cantidad en **litros** (1 L = precio del litro).
bool cartQuantityUsesBaseUnits(CartItemModel item) {
  if (!cartLineUsesConfigurablePresentation(item)) return false;
  final bt = item.product.baseUnitType;
  if (bt != kBaseUnitGramos && bt != kBaseUnitMililitros) return false;
  final factor = item.presentationConversionFactor ?? 1;
  return factor <= 1;
}

/// Sufijo del campo cantidad (L, kg, ml, g, und).
String cartQuantityFieldSuffix(CartItemModel item) {
  return presentationQuantitySuffix(item.presentationLabelForDisplay);
}

/// Abreviatura según el nombre de la presentación de venta.
String presentationQuantitySuffix(String? presentationName) {
  final n = presentationName?.trim().toLowerCase() ?? '';
  if (n == 'mililitro' || n == 'ml' || n == 'mililitros') return 'ml';
  if (n == 'litro' || n == 'l' || n == 'litros') return 'L';
  if (n == 'gramo' || n == 'g' || n == 'gramos') return 'g';
  if (n == 'kilogramo' || n == 'kg' || n == 'kilogramos') return 'kg';
  if (n == 'unidad' || n == 'und' || n == 'unidades') return 'und';
  if (n == 'sixpack' || n == 'six' || n == 'sixpacks') return 'six';
  if (n == 'docena' || n == 'doc' || n == 'docenas') return 'doc';
  if (n == 'caja' || n == 'caj' || n == 'cajas') return 'caj';
  return 'und';
}

/// Etiqueta bajo el nombre en carrito.
String cartLineSubtitle(CartItemModel item) {
  final pres = item.presentationLabelForDisplay;
  final temp = item.temperatureLabelForDisplay;
  return '$pres · $temp';
}

/// Subtotal COP de la línea.
int cartLineSubtotalCop(CartItemModel item) {
  if (!item.isConfigurableLine) {
    final price = item.product.prices[item.priceKey] ?? 0;
    return price * item.quantity;
  }
  final price = item.unitPriceCop!;
  final factor = item.presentationConversionFactor!;
  if (factor < 1) return 0;
  if (cartQuantityUsesBaseUnits(item)) {
    return price * item.quantity;
  }
  return price * item.quantity;
}

/// Unidades a descontar de [ProductModel.stockUnits] (siempre en unidad base).
int cartLineUnitsToDeduct(CartItemModel item) {
  if (cartLineUsesConfigurablePresentation(item)) {
    if (cartQuantityUsesBaseUnits(item)) {
      return item.quantity;
    }
    return item.quantity * item.presentationConversionFactor!;
  }
  return item.quantity * item.product.unitsPerPresentation(item.unitType);
}

/// Paso al pulsar + / − en el resumen.
int cartQuantityStep(CartItemModel item) {
  if (cartQuantityUsesBaseUnits(item)) return 1;
  return 1;
}

/// Precio unitario mostrado bajo la cantidad.
String cartLineUnitPriceHint(CartItemModel item) {
  if (!item.isConfigurableLine) return '';
  final price = item.unitPriceCop!;
  if (cartQuantityUsesBaseUnits(item)) {
    final suffix = conversionSuffixForBaseUnit(item.product.baseUnitType);
    return '$price COP / $suffix';
  }
  final suffix = presentationQuantitySuffix(item.presentationDisplayName);
  return '$price COP / $suffix';
}
