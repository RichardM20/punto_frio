import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Grilla filtrable de productos en registrar venta ([SalesPage]).
///
/// El botón agregar abre [openAddSaleLineSheet].
class ListProducts extends GetView<SalesController> {
  ListProducts({super.key});

  final inventoryController = InventoryController.to;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchProductInput(
          hintText: 'Buscar producto',
          controller: inventoryController.productSearchController,
          onChanged: controller.updateProductSearchQuery,
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Obx(() {
                  controller.selectedTemp.value;
                  if (inventoryController.products.isEmpty) {
                    return const Center(
                      child: Text('No hay productos en inventario'),
                    );
                  }
                  final visibleProducts = controller.filterProductsForSale(
                    inventoryController.products.toList(),
                  );
                  if (visibleProducts.isEmpty) {
                    return const Center(
                      child: Text(
                        'No hay productos que coincidan con la búsqueda',
                      ),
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
                          childAspectRatio: .95,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: visibleProducts.length,
                        itemBuilder: (context, index) {
                          final product = visibleProducts[index];
                          return GestureDetector(
                            onTap: () => openAddSaleLineSheet(product),
                            child: SaleProductCard(
                              product: product,
                              onAdd: () => openAddSaleLineSheet(product),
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
        ),
      ],
    );
  }
}
