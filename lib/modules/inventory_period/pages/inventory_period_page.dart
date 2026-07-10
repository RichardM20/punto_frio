import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/actions/inventory_period_flow.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/controllers/inventory_period_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/mobile/inventory_period_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_body_web.dart';

/// Pantalla principal «Arqueo de inventario».
class InventoryPeriodPage extends GetView<InventoryPeriodController> {
  const InventoryPeriodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final props = InventoryPeriodBodyProps(
        openPeriod: controller.openPeriod.value,
        closedPeriods: controller.closedPeriods.toList(),
        activeSnapshot: controller.activeSnapshot.value,
        lastClosedLabel: controller.lastClosedLabel(),
        purchaseCountPreview: controller.purchaseCountPreview.value,
        purchasesCostPreviewCop: controller.purchasesCostPreviewCop.value,
        loading: controller.loading.value,
        submitting: controller.submitting.value,
        onRefresh: controller.reload,
        onStartOpen: () => startInventoryPeriodOpenFlow(controller),
        onStartClose: () => startInventoryPeriodCloseFlow(controller),
        onViewClosed: controller.viewClosedPeriod,
        onBackFromSummary: controller.clearActiveSnapshot,
        products: controller.products.toList(),
      );

      return CustomScaffold(
        title: 'Arqueo de inventario',
        bodyMobile: InventoryPeriodBodyMobile(props: props),
        bodyWeb: InventoryPeriodBodyWeb(props: props),
      );
    });
  }
}
