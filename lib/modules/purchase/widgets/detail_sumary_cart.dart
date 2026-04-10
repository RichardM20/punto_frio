import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';

class DetailSumaryCart extends GetView<PurchaseController> {
  const DetailSumaryCart({super.key});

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
            PaymentMethodAccountSelector(
              paymentMethod: controller.purchasePaymentMethod,
              selectedAccount: controller.selectedPurchaseAccount,
              onSelectAccount: controller.selectPurchaseAccount,
              accountDropdownLabel: 'Cuenta de pago',
              showBalanceNextToAccountName: true,
            ),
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
            Obx(
              () => PrimaryButton(
                label: 'CARGAR AL INVENTARIO',
                icon: Icons.inventory_2_outlined,
                onPressed: controller.isProcessing.value
                    ? null
                    : controller.confirmPurchase,
                color: Colors.green.shade700,
                isLoading: controller.isProcessing.value,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
