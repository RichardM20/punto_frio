import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/purchase.dart';

/// Pantalla de detalle de una compra (reemplaza al antiguo bottom sheet).
class PurchaseDetailPage extends GetView<PurchaseHistoryController> {
  const PurchaseDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final purchase = Get.arguments as PurchaseModel;

    return Scaffold(
      backgroundColor: AppDesignColors.background,
      appBar: AppBar(
        title: const Text('Detalle de compra'),
        backgroundColor: AppDesignColors.primary,
        foregroundColor: AppDesignColors.onPrimary,
        iconTheme: const IconThemeData(color: AppDesignColors.onPrimary),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            controller.clearDetails();
            Get.back<void>();
          },
        ),
      ),
      body: Obx(() {
        if (controller.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final details = controller.details;
        final splits = controller.paymentSplits;

        return ResponsivePageWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 16, bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                PurchaseDetailTotalHeroCard(purchase: purchase),
                PurchaseDetailSupplierSection(purchase: purchase),
                PurchaseDetailPaymentSplitsSection(splits: splits),
                PurchaseDetailProductsSection(
                  details: details,
                  itemsCount: purchase.itemsCount,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
