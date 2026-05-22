import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Listado filtrable de productos para surtir ([PurchasePage]).
class PurchaseProductList extends GetView<InventoryController> {
  PurchaseProductList({super.key});

  final _searchController = InventoryController.to.productSearchController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchProductInput(
          controller: _searchController,
          onChanged: controller.filterProducts,
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.products.isEmpty) {
              return Center(
                child: Text(
                  'No hay productos en inventario',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              );
            }
            final items = controller.filteredProducts;
            if (items.isEmpty) {
              return Center(
                child: Text(
                  'No hay productos que coincidan con la búsqueda',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final useGrid = constraints.maxWidth >= 520;
                if (useGrid) {
                  final cross = LayoutService.crossAxisCountForWidth(
                    constraints.maxWidth,
                  );
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cross,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.4,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final product = items[index];
                      return PurchaseProductCard(
                        product: product,
                        onAdd: () => openAddPurchaseLineSheet(product),
                      );
                    },
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = items[index];
                    return PurchaseProductCard(
                      product: product,
                      onAdd: () => openAddPurchaseLineSheet(product),
                    );
                  },
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
