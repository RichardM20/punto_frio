import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/actions/inventory_period_flow.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/controllers/inventory_period_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/mobile/inventory_period_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_body_web.dart';

/// Pantalla principal «Arqueo de inventario».
///
/// Al entrar se abre automáticamente el conteo físico (arqueo en un solo paso):
/// el módulo se entiende como «voy a hacer arqueo». Si el usuario cancela, cae
/// en la vista con historial y puede rehacerlo cuando quiera.
class InventoryPeriodPage extends StatefulWidget {
  const InventoryPeriodPage({super.key});

  @override
  State<InventoryPeriodPage> createState() => _InventoryPeriodPageState();
}

class _InventoryPeriodPageState extends State<InventoryPeriodPage> {
  InventoryPeriodController get _controller => Get.find();
  bool _autoStartRequested = false;

  void _maybeAutoStartArqueo() {
    if (_autoStartRequested) return;
    if (!_controller.ready.value) return;
    if (_controller.activeSnapshot.value != null) return;
    if (_controller.products.isEmpty) return;

    _autoStartRequested = true;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      _maybeAutoStartArqueo();

      final props = InventoryPeriodBodyProps(
        closedPeriods: _controller.closedPeriods.toList(),
        activeSnapshot: _controller.activeSnapshot.value,
        lastClosedLabel: _controller.lastClosedLabel(),
        loading: _controller.loading.value,
        submitting: _controller.submitting.value,
        onRefresh: _controller.reload,
        onStartOpen: () => startInventoryPeriodFlow(_controller),
        onViewClosed: _controller.viewClosedPeriod,
        onBackFromSummary: _controller.clearActiveSnapshot,
      );

      return CustomScaffold(
        title: 'Arqueo de inventario',
        bodyMobile: InventoryPeriodBodyMobile(props: props),
        bodyWeb: InventoryPeriodBodyWeb(props: props),
      );
    });
  }
}
