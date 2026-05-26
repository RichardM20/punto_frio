import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';

/// Tarjeta verde con total de ventas del periodo y fecha de balance.
class HistorySalesSummaryCard extends GetView<HistoryController> {
  const HistorySalesSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final busy =
          controller.isLoading.value ||
          controller.isCategoryFilterLoading.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppDesignColors.success,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'VENTAS DEL PERIODO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              busy ? '—' : controller.periodTotal.toCOP,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 6,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: Colors.white70,
                ),
                Flexible(
                  child: Text(
                    busy
                        ? 'Balance consolidado: —'
                        : 'Balance consolidado: ${controller.periodBalanceLabel}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
