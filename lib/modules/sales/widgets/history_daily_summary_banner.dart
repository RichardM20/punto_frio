import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';

/// Encabezado con selector de día y total de ventas del día filtrado.
class HistoryDailySummaryBanner extends GetView<HistoryController> {
  const HistoryDailySummaryBanner({super.key});

  Future<void> _pickFilterDate(BuildContext context) async {
    final picked = await pickCalendarDayForFilter(
      context,
      initialDate: controller.filterDay.value,
    );
    if (picked != null) {
      await controller.loadSalesForDay(day: picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Obx(
            () => TextButton.icon(
              onPressed: () => _pickFilterDate(context),
              icon: const Icon(
                Icons.calendar_month,
                color: Colors.white,
                size: 22,
              ),
              label: Text(
                DateFormat.yMMMEd('es').format(controller.filterDay.value),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const Text(
            'VENTAS DEL DÍA',
            style: TextStyle(color: Colors.white70),
          ),
          Obx(
            () => Text(
              controller.dailyTotal.toCOP,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
