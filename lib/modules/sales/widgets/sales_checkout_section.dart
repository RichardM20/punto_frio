import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_dashed_add_button.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_section_label.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_summary_totals_card.dart';

/// Bloque de cobro: métodos de pago, descuento, resumen y total.
class SalesCheckoutSection extends GetView<SalesController> {
  const SalesCheckoutSection({super.key});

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
      routingOperation: CashShiftRoutingOperation.inboundCollection,
    );
    if (result != null) {
      controller.salePaymentSplits.add(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SalesSectionLabel('MÉTODOS DE PAGO'),
            Obx(() {
              if (controller.salePaymentSplits.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Aún no hay métodos de pago. Usa el botón de abajo.',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ).copyWith(height: 1.35),
                  ),
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < controller.salePaymentSplits.length; i++)
                    CardPaymentSplit(
                      split: controller.salePaymentSplits[i],
                      accent: AppDesignColors.success,
                      onRemove: () => controller.removeSalePaymentSplit(i),
                    ),
                ],
              );
            }),
            Obx(() {
              if (controller.salePaymentSplits.length >= 2) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SalesDashedAddButton(
                  label: 'Agregar método de pago',
                  onPressed: _openAddSalePaymentSplitSheet,
                ),
              );
            }),
            Obx(() {
              if (controller.salePaymentSplits.length != 2) {
                return const SizedBox.shrink();
              }
              return Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: controller.splitSalePaymentsFiftyFifty,
                  style: TextButton.styleFrom(
                    foregroundColor: AppDesignColors.primary,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('Repartir 50/50'),
                ),
              );
            }),
            const SizedBox(height: 20),
            PriceInputField(
              controller: controller.discountController,
              labelText: 'DESCUENTO (COP)',
              prefixIcon: Icons.sell_outlined,
              validator: (_) => null,
              onChanged: controller.updateDiscount,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Obx(
                () => Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 16),
                  child: Text(
                    'Aplicado: ${controller.effectiveDiscount.toCOP}',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            Obx(
              () => SalesSummaryTotalsCard(
                subtotalLabel: controller.subtotalBeforeDiscount.toCOP,
                discountLabel: '- ${controller.effectiveDiscount.toCOP}',
                saleDate: controller.saleBusinessDate.value,
                onPickDate: () => controller.pickSaleBusinessDate(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
