import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sales_cart_line_key.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_cart_item_entrance.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/build_cart_item.dart';

/// Lista de líneas del carrito en la pantalla de venta.
class SalesCartSection extends GetView<SalesController> {
  const SalesCartSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = controller.cart[index];
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: SalesCartItemEntrance(
                key: ValueKey(salesCartLineKey(item)),
                staggerIndex: index,
                child: BuildCartItem(item: item, index: index),
              ),
            );
          },
          childCount: controller.cart.length,
        ),
      ),
    );
  }
}
