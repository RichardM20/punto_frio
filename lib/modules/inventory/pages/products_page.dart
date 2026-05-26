import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/actions/run_legacy_product_migration.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Listado de productos del inventario con filtro por nombre.
///
/// Usa [InventoryController.filterProducts] y [CustomTextField] según convención UI del repo.
class ProductsPage extends GetView<InventoryController> {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          // TODO(migration): remove after all users migrated.
          IconButton(
            icon: const Icon(Icons.auto_fix_high),
            tooltip: 'Migrar productos legacy',
            onPressed: runLegacyProductMigration,
          ),
          IconButton(
            icon: const Icon(Icons.low_priority),
            tooltip: 'Filtrar bajo stock',
            onPressed: controller.filterProductsByStock,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchProductInput(
            padding: EdgeInsets.all(16),
            controller: controller.productSearchController,
            onChanged: controller.filterProducts,
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.products.isEmpty) {
                return const Center(
                  child: Text('No hay productos registrados aún.'),
                );
              }
              if (controller.filteredProducts.isEmpty) {
                return const Center(
                  child: Text(
                    'No hay productos que coincidan con la búsqueda.',
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                physics: const ClampingScrollPhysics(),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: controller.filteredProducts.map((product) {
                    return SizedBox(
                      width: LayoutService.inventoryMobileCardMaxWidth,
                      child: GestureDetector(
                        onTap: () => openConfigureProductPage(product: product),
                        child: CardInventoryProduct(
                          product: product,
                          expandInGridCell: false,
                        ),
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
        onPressed: openConfigureProductPage,
        label: const Text('Añadir producto'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
