import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_cart_section.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_checkout_section.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_total_due_row.dart';

/// Resumen de venta en bottom sheet: cabecera y confirmación fijas, cuerpo con scroll.
class SalesSummary extends GetView<SalesController> {
  const SalesSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Resumen de venta',
      titleTrailing: IconButton(
        tooltip: 'Vaciar carrito',
        onPressed: controller.clearSaleDraft,
        icon: Icon(Icons.delete_outline, color: AppDesignColors.error),
      ),
      body: const CustomScrollView(
        physics: ClampingScrollPhysics(),
        slivers: [
          SalesCartSection(),
          SalesCheckoutSection(),
        ],
      ),
      footer: Obx(() {
        final busy = controller.isProcessing.value;
        final ok = controller.salePaymentsMatchTotal;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SalesTotalDueRow(),
            const SizedBox(height: 12),
            Row(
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
            ),
          ],
        );
      }),
    );
  }
}
