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
    final usesWideLayout = PlatformLayout.usesWideLayoutForContext(context);

    return Obx(() {
      final props = WeekSummaryBodyProps(
        snapshot: controller.snapshot.value,
        showOwnerProfitDisposition: controller.monthDispositionSectionVisible,
        calendarMonthKey: controller.calendarMonthKey.value,
        dispositionStatus: controller.ownerProfitDispositionStatus.value,
        monthFilterActive:
            controller.periodGranularity.value == PeriodFilter.month,
        canRecordDisposition: controller.canRecordOwnerProfitDisposition,
        dispositionLoading: controller.dispositionLoading.value,
        dispositionSubmitting: controller.dispositionSubmitting.value,
        onRecaudar: controller.openRecaudarSheet,
        onReinvertir: controller.confirmReinvertir,
        onOpenHistory: () =>
            Get.toNamed(Routes.OWNER_PROFIT_DISPOSITION_HISTORY),
        onPeriodChanged: controller.onPeriodChanged,
        onPeriodGranularityChanged: controller.onPeriodGranularityChanged,
        loading: controller.loading.value,
        onRefresh: controller.loadSnapshot,
      );

      return CustomScaffold(
        title: 'Semana a semana',
        actions: usesWideLayout
            ? [
                IconButton(
                  icon: const Icon(Icons.history),
                  tooltip: 'Historial de disposiciones',
                  onPressed: props.onOpenHistory,
                ),
              ]
            : null,
        floatingActionButton: usesWideLayout
            ? null
            : FloatingActionButton(
                onPressed: props.onOpenHistory,
                tooltip: 'Historial de disposiciones',
                child: const Icon(Icons.history),
              ),
        bodyMobile: WeekSummaryBodyMobile(props: props),
        bodyWeb: WeekSummaryBodyWeb(props: props),
      );
    });
  }
}
