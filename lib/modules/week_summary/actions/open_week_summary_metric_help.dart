import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';

/// Abre el modal informativo de un KPI del resumen semanal.
void openWeekSummaryMetricHelp(
  BuildContext context, {
  required WeekSummaryMetricId metricId,
}) {
  final def = kWeekSummaryMetricDefs[metricId];
  if (def == null) return;

  Get.dialog<void>(
    CustomAlertDialog(
      title: def.helpTitle,
      saveButtonLabel: 'ENTENDIDO',
      showCancelButton: false,
      content: Text(
        def.helpBody,
        style: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
      onSave: () => Get.back<void>(),
    ),
    barrierDismissible: true,
  );
}
