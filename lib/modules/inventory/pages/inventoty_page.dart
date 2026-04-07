import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class InventoryPage extends GetView<InventoryController> {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Cervezas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.low_priority),
            onPressed: () {
              // Aquí filtraremos visualmente los de bajo stock
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.red),
            onPressed: () async {
              await AuthController.to.logout();
              Get.offAndToNamed(Routes.LOGIN);
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.products.isEmpty) {
          return const Center(child: Text('No hay productos registrados aún.'));
        }

        // Layout adaptable: Si el ancho es mayor a 600px (Web/Tablet), usa Grid
        return LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = LayoutService.crossAxisCountForWidth(
              constraints.maxWidth,
            );

            return GridView.builder(
              padding: const EdgeInsets.only(
                left: 10,
                right: 10,
                top: 10,
                bottom: 80,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: controller.products.length,
              itemBuilder: (context, index) {
                final product = controller.products[index];
                return Card(
                  elevation: 4,
                  color: product.hasLowStock ? Colors.orange.shade50 : null,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sports_bar_outlined,
                          size: 50,
                          color: Colors.amber,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        Text('Stock: ${product.stockUnits} unds'),
                        if (product.hasLowStock)
                          const Text(
                            '¡REABASTECER!',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.toNamed(Routes.PRODUCTFORMPAGE);
        },
        label: const Text('Nueva Cerveza'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
