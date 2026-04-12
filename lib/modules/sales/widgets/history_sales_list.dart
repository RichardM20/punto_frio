import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_sale_card.dart';

/// Lista del día con pull-to-refresh, estados vacío y carga.
class HistorySalesList extends GetView<HistoryController> {
  const HistorySalesList({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.sales.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.refreshCurrentDay,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 120),
              Center(child: Text('Sin ventas en este día')),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshCurrentDay,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: controller.sales.length,
          itemBuilder: (context, index) =>
              HistorySaleCard(sale: controller.sales[index]),
        ),
      );
    });
  }
}
