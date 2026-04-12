import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/controllers/inventory_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/purchase_weighted_preview_section.dart';

class DetailSumaryCart extends GetView<PurchaseController> {
  const DetailSumaryCart({super.key});

  /// Abre el diálogo de alta de tramo y añade el resultado al controlador de compra.
  Future<void> _openAddPurchasePaymentSplitSheet() async {
    if (controller.purchasePaymentSplits.length >= 2) return;
    final allocated = controller.purchasePaymentSplits.fold<int>(
      0,
      (a, s) => a + s.amountCop,
    );
    final result = await showAddPaymentSplitDialog(
      lockedAccountType: PaymentSplit.lockedTypeForSecondSplit(
        controller.purchasePaymentSplits,
      ),
      excludedAccountIds: PaymentSplit.usedFinancialAccountIds(
        controller.purchasePaymentSplits,
      ),
      totalDueCop: controller.totalPurchaseCost,
      alreadyAllocatedCop: allocated,
    );
    if (result != null) {
      controller.purchasePaymentSplits.add(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        height: Get.height * 0.7,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SingleChildScrollView(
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
              Obx(
                () => ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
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
              const Divider(height: 12),

              Obx(() {
                if (controller.purchasePaymentSplits.isEmpty) {
                  return Text(
                    'Agrega uno o dos métodos de pago con el botón de abajo.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  );
                }
                return PaymentSplitCard(
                  salePaymentSplits: controller.purchasePaymentSplits,
                  amountColor: Colors.indigo.shade700,
                  onRemove: (index) =>
                      controller.removePurchasePaymentSplit(index),
                );
              }),
              Obx(() {
                if (controller.purchasePaymentSplits.length >= 2) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openAddPurchasePaymentSplitSheet,
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar método de pago'),
                    ),
                  ),
                );
              }),
              Obx(() {
                if (controller.purchasePaymentSplits.length != 2) {
                  return const SizedBox.shrink();
                }
                return TextButton(
                  onPressed: controller.splitPurchasePaymentsFiftyFifty,
                  child: const Text('Repartir 50/50'),
                );
              }),
              Obx(() {
                if (controller.purchasePaymentSplits.isEmpty) {
                  return const SizedBox.shrink();
                }
                if (controller.purchasePaymentsMatchTotal) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'La suma debe ser ${controller.totalPurchaseCost.toCOP}.',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 13,
                    ),
                  ),
                );
              }),
              Obx(
                () => SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Actualizar precios de venta con el nuevo costo'),
                  subtitle: Text(
                    'Si está desactivado, solo se guarda el costo por caja (promedio). '
                    'Si está activado, los precios se recalculan solo si el cambio de costo '
                    'por caja es al menos ${kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices.toCOP}.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  value: controller.applyWeightedRetailPricesOnPurchase.value,
                  onChanged: (v) =>
                      controller.applyWeightedRetailPricesOnPurchase.value = v,
                ),
              ),
              Obx(() {
                final n = controller.purchaseItems.length;
                final inv = InventoryController.to.products.length;
                final retailOn =
                    controller.applyWeightedRetailPricesOnPurchase.value;
                if (n == 0) return const SizedBox.shrink();
                final rows = controller.computeWeightedPurchasePreview();
                return Padding(
                  key: ValueKey<String>('pw:$n:$inv:$retailOn'),
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: PurchaseWeightedPreviewSection(rows: rows),
                );
              }),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL COMPRA:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Obx(
                      () => Text(
                        controller.totalPurchaseCost.toCOP,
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
              const SizedBox(height: 8),
              Obx(() {
                final busy = controller.isProcessing.value;
                final ok = controller.purchasePaymentsMatchTotal;
                return PrimaryButton(
                  label: 'CARGAR AL INVENTARIO',
                  icon: Icons.inventory_2_outlined,
                  onPressed: busy || !ok ? null : controller.confirmPurchase,
                  color: Colors.green.shade700,
                  isLoading: busy,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
