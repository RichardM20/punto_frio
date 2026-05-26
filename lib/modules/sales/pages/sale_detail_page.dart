import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Pantalla de detalle de una venta (reemplaza al antiguo bottom sheet).
class SaleDetailPage extends GetView<HistoryController> {
  const SaleDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sale = Get.arguments as SaleModel;

    return Scaffold(
      backgroundColor: AppDesignTokens.background,
      appBar: AppBar(
        title: const Text('Detalle de venta'),
        backgroundColor: AppDesignTokens.primary,
        foregroundColor: AppDesignTokens.onPrimary,
        iconTheme: const IconThemeData(color: AppDesignTokens.onPrimary),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            controller.clearDetails();
            Get.back<void>();
          },
        ),
      ),
      body: Obx(() {
        final details = controller.details;
        final splits = controller.paymentSplits;
        final isLoading = details.isEmpty && splits.isEmpty;

        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ResponsivePageWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 16, bottom: 40),
            child: Column(
              spacing: 24,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SaleDetailTotalHeroCard(sale: sale),
                SaleDetailPaymentSplitsSection(splits: splits),
                SaleDetailProductsSection(
                  details: details,
                  itemsCount: sale.itemsCount,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
