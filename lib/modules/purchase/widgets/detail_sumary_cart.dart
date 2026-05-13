import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';
import 'package:punto_frio_donde_angel/modules/purchase/purchase.dart';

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
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final theme = Theme.of(context);
    final accent = Colors.indigo.shade700;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Resumen de compra',
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var index = 0;
                      index < controller.purchaseItems.length;
                      index++
                    )
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          elevation: 0,
                          color: Colors.grey.shade100,
                          child: ListTile(
                            title: Text(
                              controller.purchaseItems[index].product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Ingresan: ${controller.purchaseItems[index].quantity} '
                              '${controller.purchaseItems[index].unitType.label} x '
                              '${controller.purchaseItems[index].cost?.toCOP}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                controller.removeItem(index);
                                if (controller.purchaseItems.isEmpty) {
                                  Get.back<void>();
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider(height: 24)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Obx(() {
                if (controller.purchasePaymentSplits.isEmpty) {
                  return Text(
                    'Agrega uno o dos métodos de pago con el botón de abajo.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  );
                }
                return PaymentSplitCard(
                  salePaymentSplits: controller.purchasePaymentSplits,
                  amountColor: accent,
                  onRemove: (index) =>
                      controller.removePurchasePaymentSplit(index),
                );
              }),
            ),
          ),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.purchasePaymentSplits.length >= 2) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
          ),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.purchasePaymentSplits.length != 2) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: TextButton(
                  onPressed: controller.splitPurchasePaymentsFiftyFifty,
                  child: const Text('Repartir 50/50'),
                ),
              );
            }),
          ),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.purchasePaymentSplits.isEmpty) {
                return const SizedBox.shrink();
              }
              if (controller.purchasePaymentsMatchTotal) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Text(
                  'La suma debe ser ${controller.totalPurchaseCost.toCOP}.',
                  style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
                ),
              );
            }),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            sliver: SliverToBoxAdapter(
              child: Obx(() {
                final n = controller.purchaseItems.length;
                final inv = InventoryController.to.products.length;
                if (n == 0) return const SizedBox.shrink();
                final retailSig = controller
                    .applyWeightedRetailPricesByProductId
                    .entries
                    .map((e) => '${e.key}:${e.value}')
                    .join('|');
                final rows = controller.computeWeightedPurchasePreview();
                return PurchaseWeightedPreviewSection(
                  key: ValueKey<String>('pw:$n:$inv:$retailSig'),
                  rows: rows,
                );
              }),
            ),
          ),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TOTAL COMPRA:',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  controller.totalPurchaseCost.toCOP,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 8),
          OutlinedPrimaryButton(
            label: 'Cerrar',
            icon: Icons.close,
            onPressed: () => Get.back<void>(),
          ),
        ],
      ),
    );
  }
}
