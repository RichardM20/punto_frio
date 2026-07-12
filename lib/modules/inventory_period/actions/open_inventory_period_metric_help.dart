import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/utils/inventory_period_metric_definitions.dart';

/// Abre modal de ayuda para un KPI del arqueo.
void openInventoryPeriodMetricHelp(
  BuildContext context, {
  required InventoryPeriodMetricId metricId,
}) {
  final def = kInventoryPeriodMetricDefs[metricId];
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
