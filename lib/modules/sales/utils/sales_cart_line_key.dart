import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';

/// Clave estable por línea del carrito (fusiona misma presentación/temperatura).
String salesCartLineKey(CartItemModel item) {
  final presentation = item.salePresentationId?.trim().isNotEmpty == true
      ? item.salePresentationId!
      : item.unitType.value;
  return '${item.product.id}|$presentation|${item.temperature.value}';
}
