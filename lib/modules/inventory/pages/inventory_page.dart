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
              controller.filterProductsByStock();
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
      body: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FinancialAccountsSection(),
          Expanded(
            child: Obx(() {
              final products = controller.filteredProducts.isEmpty
                  ? controller.products
                  : controller.filteredProducts;
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (products.isEmpty) {
                return const Center(
                  child: Text('No hay productos registrados aún.'),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                physics: const ClampingScrollPhysics(),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: products.map((product) {
                    return SizedBox(
                      width: LayoutService.inventoryMobileCardMaxWidth,
                      child: CardInventoryProduct(
                        product: product,
                        expandInGridCell: false,
                      ),
                    );
                  }).toList(),
                ),
              );
            }),
          ),
        ],
      ),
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
