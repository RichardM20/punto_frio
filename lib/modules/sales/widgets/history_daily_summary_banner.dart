import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';

/// Encabezado con selector de periodo y total de ventas del rango filtrado.
class HistoryDailySummaryBanner extends GetView<HistoryController> {
  const HistoryDailySummaryBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        spacing: 12,
        children: [
          PeriodSelector(
            onPeriodChanged: (range) =>
                controller.loadSalesForRange(range: range),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Text(
                  'VENTAS DEL PERIODO',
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
          ),
        ],
      ),
    );
  }
}
