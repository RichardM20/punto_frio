import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Producto surtible con [ProductModel.salePresentations] no vacío.
bool isConfigurablePurchaseProduct(ProductModel product) =>
    isConfigurableSaleProduct(product);

/// Presentaciones disponibles para compra (no filtra por precio de venta).
List<SalePresentationPick> purchasePresentationPicks(ProductModel product) {
  if (!isConfigurablePurchaseProduct(product)) return [];
  return [
    for (final p in product.salePresentations)
      SalePresentationPick(
        id: p.id,
        name: p.name,
        conversionFactor: p.conversionFactor,
        priceCop: 0,
      ),
  ];
}

/// Única presentación de compra, o `null` si hay 0 o más de una.
SalePresentationPick? solePurchasePresentationPick(ProductModel product) {
  final picks = purchasePresentationPicks(product);
  if (picks.length != 1) return null;
  return picks.first;
}

/// Texto de stock en tarjeta de compra.
String purchaseProductStockLabel(ProductModel product) {
  final unit = stockTotalBaseLabel(product.baseUnitType).toLowerCase();
  return '${product.stockUnits} $unit';
}

/// Subtítulo de línea en resumen de compra.
String purchaseCartLineIngressLabel(CartItemModel item) {
  final qty = item.quantity;
  final suffix = cartQuantityLabelForPurchase(item);
  final units = item.unitsToDeduct;
  final base = stockTotalBaseLabel(item.product.baseUnitType).toLowerCase();
  final cost = item.cost?.toCOP ?? r'$0';
  return 'Ingresan: $qty $suffix ($units $base) · $cost';
}

/// Sufijo de cantidad en compra configurable o legacy.
String cartQuantityLabelForPurchase(CartItemModel item) {
  if (cartLineUsesConfigurablePresentation(item)) {
    return presentationQuantitySuffix(item.presentationDisplayName);
  }
  return item.unitType.label.toLowerCase();
}
