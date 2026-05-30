import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/detail_sumary_cart.dart';

/// Barra inferior con acción para abrir el resumen de la compra en curso.
class PurchaseReviewSummaryBar extends GetView<PurchaseController> {
  const PurchaseReviewSummaryBar({super.key});

  /// Abre el resumen de compra en bottom sheet.
  ///
  /// Nota de flujo: el borrador (ítems, tramos y toggle de precios) se limpia
  /// desde [PurchaseController.clearPurchaseDraft] al confirmar compra o cuando
  /// el flujo externo decida reiniciar el estado.
  void _showReviewModal() {
    Get.bottomSheet<void>(
      const DetailSumaryCart(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.purchaseItems.isEmpty) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppDesignColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppDesignColors.onSurface.withValues(alpha: 0.01),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: PrimaryButton(
            label: 'REVISAR ENTRADA',
            icon: Icons.shopping_cart_checkout,
            color: AppDesignColors.primary,
            onPressed: _showReviewModal,
          ),
        ),
      );
    });
  }
}
