import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';
import 'package:punto_frio_donde_angel/modules/purchase/purchase.dart';
import 'package:punto_frio_donde_angel/modules/purchase/actions/open_edit_purchase_line_sheet.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/review/purchase_review_cart_line_tile.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/review/purchase_supplier_block.dart';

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
      routingOperation: CashShiftRoutingOperation.outboundPayment,
    );
    if (result != null) {
      controller.purchasePaymentSplits.add(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final accent = AppDesignColors.primary;
    final usesWide = PlatformLayout.usesWideLayoutForContext(context);
    final sheetMaxW = usesWide ? LayoutService.bottomSheetMaxW(context) : null;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      maxWidth: sheetMaxW,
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
                        child: PurchaseReviewCartLineTile(
                          index: index,
                          item: controller.purchaseItems[index],
                          onEdit: () => openEditPurchaseLineSheet(index),
                          onRemove: () {
                            controller.removeItem(index);
                            if (controller.purchaseItems.isEmpty) {
                              Get.back<void>();
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: Divider(height: 24)),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
            sliver: SliverToBoxAdapter(child: PurchaseSupplierBlock()),
          ),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.selectedSupplier.value != null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Text(
                  'Selecciona un proveedor para continuar.',
                  style: AppDesignTextStyles.regularInter13(
                    AppDesignColors.onWarning,
                  ),
                ),
              );
            }),
          ),
          const SliverToBoxAdapter(child: Divider(height: 24)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Obx(() {
                if (controller.purchasePaymentSplits.isEmpty) {
                  return Text(
                    'Agrega uno o dos métodos de pago con el botón de abajo.',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.onSurfaceVariant,
                    ),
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
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: OutlinedPrimaryButton(
                  label: 'Agregar método de pago',
                  icon: Icons.add,
                  color: AppDesignColors.primary,
                  onPressed: _openAddPurchasePaymentSplitSheet,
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
                  style: TextButton.styleFrom(
                    foregroundColor: AppDesignColors.primary,
                  ),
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
                  style: AppDesignTextStyles.regularInter13(
                    AppDesignColors.onWarning,
                  ),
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
                  style: AppDesignTextStyles.semiboldInter14(),
                ),
                Text(
                  controller.totalPurchaseCost.toCOP,
                  style: AppDesignTextStyles.extraBoldInter18(accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final busy = controller.isProcessing.value;
            final ok = controller.canConfirmPurchase;
            return PrimaryButton(
              label: 'CARGAR AL INVENTARIO',
              icon: Icons.inventory_2_outlined,
              onPressed: busy || !ok ? null : controller.confirmPurchase,
              color: AppDesignColors.onSuccess,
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
