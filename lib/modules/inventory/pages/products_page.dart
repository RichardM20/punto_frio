import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/actions/export_product_sale_prices_pdf.dart';
import 'package:punto_frio_donde_angel/modules/inventory/actions/run_legacy_product_migration.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Listado de productos del inventario con filtro por nombre.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  bool _exportingPdf = false;

  InventoryController get controller => Get.find<InventoryController>();

  Future<void> _onExportPdf() async {
    if (_exportingPdf) return;
    setState(() => _exportingPdf = true);
    try {
      await exportProductSalePricesPdf();
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final caps = AuthorizationService.instance.capabilities;
    final canManage = caps.canEditProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          if (caps.canEditProducts)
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
            padding: const EdgeInsets.all(16),
            controller: controller.productSearchController,
            onChanged: controller.filterProducts,
          ),
          Obx(() {
            if (controller.isLoading.value || controller.products.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ProductsInventoryValueBanner(
                totalCop: controller.totalInventoryValueCop,
                exportingPdf: _exportingPdf,
                onExportCatalog: _exportingPdf ? null : _onExportPdf,
              ),
            );
          }),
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
                        onTap: canManage
                            ? () => openConfigureProductPage(product: product)
                            : null,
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
      floatingActionButton: caps.canCreateProducts
          ? FloatingActionButton.extended(
              onPressed: openConfigureProductPage,
              label: const Text('Añadir producto'),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }
}
