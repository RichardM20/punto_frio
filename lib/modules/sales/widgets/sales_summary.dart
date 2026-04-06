import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class SalesSummary extends GetView<SalesController> {
  const SalesSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: context.height * .9),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: AlignmentGeometry.center,
                child: const Text(
                  'RESUMEN DE VENTA',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              IconButton(
                onPressed: () {
                  controller.cart.clear();
                },
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red.shade400,
                ),
              ),
            ],
          ),
          const Divider(),

          // Lista de productos en el carrito
          Flexible(
            child: Obx(
              () => ListView.builder(
                shrinkWrap: true,
                itemCount: controller.cart.length,
                itemBuilder: (context, index) {
                  final product = controller.cart.elementAt(index);

                  return _buildCartItem(product, index);
                },
              ),
            ),
          ),

          const Divider(),
          Obx(
            () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL A COBRAR:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    controller.totalSales.toCOP,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Obx(
            () => PrimaryButton(
              label: controller.isProcessing.value
                  ? 'PROCESANDO...'
                  : 'CONFIRMAR VENTA',
              icon: Icons.check_circle,
              onPressed: controller.isProcessing.value
                  ? () {}
                  : () {
                      Get.back(); // Cierra el bottomsheet
                      controller.confirmSale();
                    },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItemModel item, int index) {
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
