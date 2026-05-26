import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Resumen de venta en bottom sheet: cabecera y confirmación fijas, cuerpo con scroll.
class SalesSummary extends GetView<SalesController> {
  const SalesSummary({super.key});

  Future<void> _openAddSalePaymentSplitSheet() async {
    if (controller.salePaymentSplits.length >= 2) return;
    final allocated = controller.salePaymentSplits.fold<int>(
      0,
      (a, s) => a + s.amountCop,
    );
    final result = await showAddPaymentSplitDialog(
      lockedAccountType: PaymentSplit.lockedTypeForSecondSplit(
        controller.salePaymentSplits,
      ),
      excludedAccountIds: PaymentSplit.usedFinancialAccountIds(
        controller.salePaymentSplits,
      ),
      totalDueCop: controller.total,
      totalDueLabel: 'Total a cobrar',
      alreadyAllocatedCop: allocated,
    );
    if (result != null) {
      controller.salePaymentSplits.add(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      backgroundColor: AppDesignColors.surface,
      title: 'Resumen de venta',
      titleTrailing: IconButton(
        tooltip: 'Vaciar carrito',
        onPressed: controller.clearSaleDraft,
        icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
      ),
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          Obx(
            () => SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = controller.cart[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: BuildCartItem(item: item, index: index),
                );
              }, childCount: controller.cart.length),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Obx(() {
                    if (controller.salePaymentSplits.isEmpty) {
                      return Text(
                        'Aún no hay métodos de pago. Usa el botón de abajo.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          height: 1.35,
                        ),
                      );
                    }
                    return PaymentSplitCard(
                      salePaymentSplits: controller.salePaymentSplits,
                      amountColor: AppDesignColors.success,
                      onRemove: (index) =>
                          controller.removeSalePaymentSplit(index),
                    );
                  }),
                  Obx(() {
                    if (controller.salePaymentSplits.length >= 2) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: OutlinedPrimaryButton(
                        label: 'Agregar método de pago',
                        icon: Icons.add,
                        color: AppDesignColors.primary,
                        onPressed: _openAddSalePaymentSplitSheet,
                      ),
                    );
                  }),
                  Obx(() {
                    if (controller.salePaymentSplits.length != 2) {
                      return const SizedBox.shrink();
                    }
                    return TextButton(
                      onPressed: controller.splitSalePaymentsFiftyFifty,
                      style: TextButton.styleFrom(
                        foregroundColor: AppDesignColors.primary,
                      ),
                      child: const Text('Repartir 50/50'),
                    );
                  }),
                  const SizedBox(height: 12),
                  PriceInputField(
                    controller: controller.discountController,
                    labelText: 'Descuento (COP)',
                    prefixIcon: Icons.discount_outlined,
                    validator: (_) => null,
                    onChanged: controller.updateDiscount,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Obx(
                      () => Text(
                        'Aplicado: ${controller.effectiveDiscount.toCOP}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  Divider(height: 1, color: Colors.black54),
                  const SizedBox(height: 8),
                  Obx(
                    () => _summaryRow(
                      'Subtotal',
                      controller.subtotalBeforeDiscount.toCOP,
                    ),
                  ),
                  Obx(
                    () => _summaryRow(
                      'Descuento',
                      '- ${controller.effectiveDiscount.toCOP}',
                      valueColor: Colors.red.shade700,
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade300),
                  const SizedBox(height: 4),
                  Obx(
                    () => SaleBusinessDateRow(
                      date: controller.saleBusinessDate.value,
                      onTap: () => controller.pickSaleBusinessDate(context),
                    ),
                  ),
                  Obx(
                    () => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total a cobrar',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              color: AppDesignColors.onSurface,
                            ),
                          ),
                          Text(
                            controller.total.toCOP,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppDesignColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Obx(() {
        final busy = controller.isProcessing.value;
        final ok = controller.salePaymentsMatchTotal;
        return Row(
          spacing: 12,
          children: [
            Flexible(
              child: OutlinedPrimaryButton(
                label: 'Cancelar',
                icon: Icons.close,
                color: AppDesignColors.primary,
                onPressed: () => Get.back(),
              ),
            ),
            Flexible(
              child: PrimaryButton(
                isLoading: busy,
                label: 'Confirmar venta',
                icon: Icons.check_circle_outlined,
                color: AppDesignColors.primary,
                onPressed: busy || !ok ? null : controller.confirmSale,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.2,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
