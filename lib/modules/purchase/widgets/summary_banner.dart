import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_history_controller.dart';

class SummaryBanner extends GetView<PurchaseHistoryController> {
  const SummaryBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        spacing: 12,
        children: [
          PeriodSelector(
            onPeriodChanged: (range) =>
                controller.loadPurchasesForRange(range: range),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppDesignColors.primary,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                const Text(
                  'TOTAL COMPRAS (PERIODO)',
                  style: TextStyle(color: Colors.white70),
                ),
                Obx(
                  () => Text(
                    controller.dailyTotal.toCOP,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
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
