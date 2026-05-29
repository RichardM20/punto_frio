import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/week_summary.dart';

/// Resumen operativo «Semana a semana».
class WeekSummaryPage extends GetView<WeekSummaryController> {
  const WeekSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Semana a semana')),
      body: ResponsivePageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PeriodSelector(
              onPeriodChanged: controller.onPeriodChanged,
              onPeriodGranularityChanged: controller.onPeriodGranularityChanged,
            ),

            const SizedBox(height: 16),
            const WeekSummarySectionTitle(title: 'Resumen'),
            Obx(() {
              if (controller.loading.value &&
                  controller.snapshot.value != null) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    label: 'Actualizando datos del resumen',
                    child: const LinearProgressIndicator(minHeight: 2),
                  ),
                );
              }
              return const SizedBox(height: 8);
            }),
            Expanded(
              child: Obx(() {
                if (controller.loading.value &&
                    controller.snapshot.value == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return RefreshIndicator(
                  onRefresh: controller.loadSnapshot,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 50),
                    child: WeekSummaryBody(
                      snapshot: controller.snapshot.value,
                      showOwnerProfitDisposition:
                          controller.monthDispositionSectionVisible,
                      calendarMonthKey: controller.calendarMonthKey.value,
                      dispositionStatus:
                          controller.ownerProfitDispositionStatus.value,
                      monthFilterActive:
                          controller.periodGranularity.value ==
                          PeriodFilter.month,
                      canRecordDisposition:
                          controller.canRecordOwnerProfitDisposition,
                      dispositionLoading: controller.dispositionLoading.value,
                      dispositionSubmitting:
                          controller.dispositionSubmitting.value,
                      onRecaudar: controller.openRecaudarSheet,
                      onReinvertir: controller.confirmReinvertir,
                      onOpenHistory: () =>
                          Get.toNamed(Routes.OWNER_PROFIT_DISPOSITION_HISTORY),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
