import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

class HistoryPage extends GetView<HistoryController> {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesignColors.background,
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Historial de ventas'),
        backgroundColor: AppDesignColors.primary,
        foregroundColor: AppDesignColors.onPrimary,
        iconTheme: const IconThemeData(color: AppDesignColors.onPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Filtros de reporte',
            onPressed: () => showCustomFiltersSheet(
              onSelectedPeriodRange: controller.loadSalesForRange,
              onSelectedCategoryId: controller.setCategoryFilter,
              onSelectedAccountTypeId: controller.setAccountTypeFilter,
              onSelectedOperatorId: controller.setOperatorFilter,
              initialRange: controller.selectedRange.value,
              initialCategoryId: controller.selectedCategoryId.value,
              initialAccountTypeId: controller.selectedAccountTypeId.value,
              initialOperatorId: controller.selectedOperatorId.value,
              operatorOptions: controller.operatorFilterOptions.toList(),
              showOperatorFilter: controller.showOperatorFilter,
            ),
          ),
        ],
      ),
      body: ResponsivePageWidth(
        child: Center(
          child: Column(
            spacing: 12,
            children: [
              const SizedBox(height: 0),
              SearchProductInput(
                padding: EdgeInsets.zero,
                controller: controller.searchController,
                hintText: 'Buscar transacciones',
                onChanged: controller.updateSearchQuery,
              ),
              const HistorySalesSummaryCard(),
              const Expanded(child: HistorySalesList()),
            ],
          ),
        ),
      ),
    );
  }
}
