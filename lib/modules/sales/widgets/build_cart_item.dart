import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

class BuildCartItem extends GetView<SalesController> {
  const BuildCartItem({super.key, required this.item, required this.index});
  final CartItemModel item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final qty = item.quantity;
    final isRemoveProduct = qty <= 1;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),

      constraints: BoxConstraints(maxWidth: 700),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Información del Producto (Nombre y Subtítulo)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.unitType.label} - ${item.temperature.label}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // 2. Controles de Cantidad y Precio
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Precio de esta línea (Subtotal)
              Text(
                item.subtotal.toCOP,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 5),
              // Botones de acción
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _qtyButton(
                    icon: !isRemoveProduct
                        ? Icons.remove_circle_outline
                        : Icons.delete_outline,
                    color: Colors.red,
                    onPressed: () => controller.decreaseQuantity(index),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '$qty',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  _qtyButton(
                    icon: Icons.add_circle_outline,
                    color: Colors.green,
                    onPressed: () => controller.addToCart(
                      product: item.product,
                      temp: item.temperature,
                      type: item.unitType,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget auxiliar para los botones pequeños de + y -
  Widget _qtyButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}
