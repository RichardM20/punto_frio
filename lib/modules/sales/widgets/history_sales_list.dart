import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_sale_card.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_sales_empty_list.dart';

/// Lista de transacciones del periodo con encabezado y pull-to-refresh.
class HistorySalesList extends GetView<HistoryController> {
  const HistorySalesList({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value ||
          controller.isCategoryFilterLoading.value ||
          controller.isAccountTypeFilterLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final list = controller.visibleSales;
      final filteringCategory =
          controller.selectedCategoryId.value != kSalesHistoryCategoryAll;
      final hasSearch = controller.searchQuery.value.trim().isNotEmpty;

      if (controller.sales.isEmpty) {
        return HistorySalesEmptyList(
          message: 'Sin ventas en este periodo',
          onRefresh: controller.loadSalesForRange,
        );
      }

      if (list.isEmpty) {
        if (hasSearch) {
          return HistorySalesEmptyList(
            message: 'Sin transacciones que coincidan con la búsqueda',
            onRefresh: controller.loadSalesForRange,
          );
        }
        if (filteringCategory) {
          return HistorySalesEmptyList(
            message:
                'Sin ventas de «${controller.selectedCategoryLabel}» en este periodo',
            onRefresh: controller.loadSalesForRange,
          );
        }
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Transacciones',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppDesignColors.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  '${list.length} registros',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadSalesForRange,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: list.length,
                itemBuilder: (context, index) =>
                    HistorySaleCard(sale: list[index]),
              ),
            ),
          ),
        ],
      );
    });
  }
}
