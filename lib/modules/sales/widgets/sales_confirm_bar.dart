import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_cash_change_block.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_total_due_row.dart';

/// Pie fijo: total a cobrar y acciones de confirmar venta.
class SalesConfirmBar extends GetView<SalesController> {
  const SalesConfirmBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),

      decoration: BoxDecoration(
        color: AppDesignColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SalesCashChangeBlock(),
          const SizedBox(height: 8),
          const SalesTotalDueRow(),
          const SizedBox(height: 12),
          Obx(() {
            final busy = controller.isProcessing.value;
            final ok = controller.salePaymentsMatchTotal;
            final hasItems = controller.cart.isNotEmpty;
            return Row(
              spacing: 12,
              children: [
                Flexible(
                  child: OutlinedPrimaryButton(
                    label: 'Vaciar',
                    icon: Icons.delete_outline,
                    color: AppDesignColors.primary,
                    onPressed: hasItems && !busy
                        ? controller.clearSaleDraft
                        : null,
                  ),
                ),
                Flexible(
                  flex: 2,
                  child: PrimaryButton(
                    isLoading: busy,
                    label: 'Confirmar venta',
                    icon: Icons.check_circle_outline,
                    color: AppDesignColors.primary,
                    onPressed: busy || !ok || !hasItems
                        ? null
                        : controller.confirmSale,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
