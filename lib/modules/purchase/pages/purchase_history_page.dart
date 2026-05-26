import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Listado de compras del periodo con detalle en pantalla dedicada.
class PurchaseHistoryPage extends GetView<PurchaseHistoryController> {
  const PurchaseHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de compras'),
        backgroundColor: AppDesignColors.primary,
        foregroundColor: AppDesignColors.onPrimary,
      ),
      body: ResponsivePageWidth(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutService.formColumnMaxWidth,
            ),
            child: Column(
              children: [
                SummaryBanner(),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.purchases.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 120),
                          Center(child: Text('Sin compras en este periodo')),
                        ],
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: controller.loadPurchasesForRange,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: controller.purchases.length,
                        itemBuilder: (context, index) {
                          return PurchaseCard(
                            purchase: controller.purchases[index],
                          );
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
