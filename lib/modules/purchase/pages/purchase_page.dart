import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class PurchasePage extends GetView<PurchaseController> {
  const PurchasePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos el controlador de inventario para listar los productos disponibles
    final inventoryCtrl = Get.find<InventoryController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Compra'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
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
              _buildPurchaseSummary(),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, ProductModel product) {
    final qtyController = TextEditingController(text: '1');
    final costController =
        TextEditingController(); // Nuevo: Controlador para el costo
    UnitType selectedType = UnitType.unit;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Surtir ${product.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<UnitType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Presentación'),
                  items: UnitType.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.label)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => selectedType = val!),
                ),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Cantidad'),
                ),
                // --- NUEVO CAMPO DE COSTO ---
                TextField(
                  controller: costController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Costo total de esta entrada',
                    prefixText: '\$ ',
                    hintText: 'Ej: 50000',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('CANCELAR'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                onPressed: () {
                  final int qty = int.tryParse(qtyController.text) ?? 0;
                  final int cost = int.tryParse(costController.text) ?? 0;

                  if (qty > 0) {
                    // Pasamos el costo al controlador
                    controller.addProductToPurchase(
                      product,
                      selectedType,
                      qty,
                      cost,
                    );
                    Get.back();
                  }
                },
                child: const Text(
                  'AGREGAR',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPurchaseSummary() {
    return Obx(() {
      if (controller.purchaseItems.isEmpty) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color.fromRGBO(0, 0, 0, .01),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: PrimaryButton(
            label: 'REVISAR ENTRADA',
            icon: Icons.shopping_cart_checkout,
            color: Colors.indigo,
            onPressed: () => _showReviewModal(), // Abre el modal de revisión
          ),
        ),
      );
    });
  }

  void _showReviewModal() {
    Get.bottomSheet(
      DetailSumaryCart(controller: controller),
      isScrollControlled: true, // Permite que el modal use el alto definido
    );
  }
}

class DetailSumaryCart extends StatelessWidget {
  const DetailSumaryCart({super.key, required this.controller});

  final PurchaseController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        height: Get.height * 0.7, // 70% de la pantalla
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resumen de Compra',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),

            const SizedBox(height: 12),

            // Lista de productos agregados
            Expanded(
              child: Obx(
                () => ListView.builder(
                  itemCount: controller.purchaseItems.length,
                  itemBuilder: (context, index) {
                    final item = controller.purchaseItems[index];
                    return Card(
                      elevation: 0,
                      color: Colors.grey.shade100,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          item.product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Ingresan: ${item.quantity} ${item.unitType.label} x ${item.cost?.toCOP}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            controller.removeItem(index);
                            if (controller.purchaseItems.isEmpty) Get.back();
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => CustomDropdownHideUnderline(
                label: 'Método de pago',
                items: AccountType.values
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.displayName),
                      ),
                    )
                    .toList(),
                initialValue: controller.purchasePaymentMethod.value,
                onChanged: (v) => controller.purchasePaymentMethod.value = v!,
              ),
            ),

            const SizedBox(height: 12),
            Obx(() {
              final fin = Get.find<FinancialAccountsController>();
              final list = fin.accountsOfType(
                controller.purchasePaymentMethod.value,
              );
              if (list.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'No hay cuentas de ${controller.purchasePaymentMethod.value.displayName}. '
                    'Crea una en Inventario (panel Cuentas).',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 13,
                    ),
                  ),
                );
              }
              return CustomDropdownHideUnderline(
                label: 'Cuenta',
                items: list
                    .map((a) => DropdownMenuItem(value: a, child: Text(a.name)))
                    .toList(),
                initialValue: controller.selectedPurchaseAccount.value,
                onChanged: controller.selectPurchaseAccount,
              );
            }),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL COMPRA:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Obx(
                    () => Text(
                      controller
                          .totalPurchaseCost
                          .toCOP, // Usando tu nueva extensión
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Botón Final de Confirmación
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: controller.isProcessing.value
                      ? null
                      : () => controller.confirmPurchase(),
                  child: controller.isProcessing.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'CARGAR AL INVENTARIO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
