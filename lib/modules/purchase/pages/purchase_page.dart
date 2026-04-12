import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class PurchasePage extends GetView<PurchaseController> {
  const PurchasePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos el controlador de inventario para listar los productos disponibles
    final inventoryCtrl = InventoryController.to;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Compra'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de compras',
            onPressed: () => Get.to(() => const PurchaseHistoryPage()),
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // 1. Selector de Producto
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar producto para surtir...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (val) => inventoryCtrl.filterProducts(val),
                ),
              ),

              // 2. Lista de productos del inventario para seleccionar
              Expanded(
                child: Obx(
                  () => ListView.builder(
                    itemCount: inventoryCtrl.filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = inventoryCtrl.filteredProducts[index];
                      return ListTile(
                        title: Text(product.name),
                        subtitle: Text(
                          'Stock actual: ${product.stockUnits} unidades',
                        ),
                        trailing: const Icon(
                          Icons.add_circle_outline,
                          color: Colors.indigo,
                        ),
                        onTap: () => _showAddDialog(context, product),
                      );
                    },
                  ),
                ),
              ),

              // 3. Resumen de la compra actual
              const PurchaseReviewSummaryBar(),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, ProductModel product) {

    Get.dialog(
      AddPurchaseProduct(product: product),
    );
  }

}
