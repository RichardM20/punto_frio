import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class ListProducts extends GetView<SalesController> {
  const ListProducts({super.key});

  @override
  Widget build(BuildContext context) {
    final inventoryExtra = Get.find<InventoryController>();

    return Expanded(
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Obx(() {
              if (inventoryExtra.products.isEmpty) {
                return const Center(
                  child: Text('No hay productos en inventario'),
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final int crossAxisCount =
                      LayoutService.crossAxisCountForWidth(
                        constraints.maxWidth,
                      );
                  return GridView.builder(
                    padding: EdgeInsets.only(
                      left: 10,
                      right: 10,
                      top: 10,
                      bottom: 160,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          crossAxisCount, // Ajustable para Web/Mobile
                      childAspectRatio: 1,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: inventoryExtra.products.length,
                    itemBuilder: (context, index) {
                      final product = inventoryExtra.products[index];
                      return InkWell(
                        onTap: () => controller.addToCart(
                          product: product,
                          temp: controller.selectedTemp.value,
                          type: controller.selectedType.value,
                        ),
                        child: Card(
                          color: Colors.amber.shade50,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.sports_bar,
                                color: Colors.amber,
                                size: 40,
                              ),
                              Flexible(
                                child: Text(
                                  product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                'Stock: ${product.stockUnits}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
