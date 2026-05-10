import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Grilla filtrable de productos en registrar venta ([SalesPage]).
///
/// Cada tarjeta muestra precio según [SalesController.selectedTemp] /
/// [SalesController.selectedType]; el botón agregar abre [openAddSaleLineSheet].
class ListProducts extends GetView<SalesController> {
  const ListProducts({super.key});

  @override
  Widget build(BuildContext context) {
    final inventoryExtra = InventoryController.to;

    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: CustomTextField(
              label: 'Buscar producto',
              hintText: 'Escribe para filtrar por nombre',
              icon: Icons.search,
              validator: (_) => null,
              onChanged: controller.updateProductSearchQuery,
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child:                   Obx(() {
                    controller.selectedTemp.value;
                    controller.selectedType.value;
                    if (inventoryExtra.products.isEmpty) {
                      return const Center(
                        child: Text('No hay productos en inventario'),
                      );
                    }
                    final visibleProducts = controller.filterProductsForSale(
                      inventoryExtra.products.toList(),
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
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    crossAxisCount, // Ajustable para Web/Mobile
                                childAspectRatio: .95,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                          itemCount: visibleProducts.length,
                          itemBuilder: (context, index) {
                            final product = visibleProducts[index];
                            return _SaleProductCard(
                              product: product,
                              selectedType: controller.selectedType.value,
                              selectedTemp: controller.selectedTemp.value,
                              onAdd: () => openAddSaleLineSheet(product),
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
      ),
    );
  }
}

class _SaleProductCard extends StatelessWidget {
  const _SaleProductCard({
    required this.product,
    required this.selectedType,
    required this.selectedTemp,
    required this.onAdd,
  });

  final ProductModel product;
  final UnitType selectedType;
  final Temperature selectedTemp;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isCold = selectedTemp == Temperature.cold;
    final selectedPrice = product.getPrice(selectedType, isCold);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2.5,
      color: Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 100,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _ProductCardImage(imageUrl: product.imageUrl),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.blueGrey.shade50.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        'STOCK: ${product.stockUnits}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.blueGrey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: Text(
                      (product.name).capitalizeFirst ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D2D2D),
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          selectedPrice <= 0 ? 'Sin precio' : selectedPrice.toCOP,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: selectedPrice <= 0
                                ? Colors.blueGrey.shade300
                                : const Color(0xFF4D67B2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Tooltip(
                        message: 'Agregar al carrito',
                        child: Material(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: onAdd,
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                Icons.add_shopping_cart_outlined,
                                size: 20,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCardImage extends StatelessWidget {
  const _ProductCardImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    if (hasImage) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackImage(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      );
    }
    return _fallbackImage();
  }

  Widget _fallbackImage() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.amber.shade50, Colors.amber.shade200],
        ),
      ),
      child: Icon(Icons.sports_bar, size: 60, color: Colors.amber.shade700),
    );
  }
}
