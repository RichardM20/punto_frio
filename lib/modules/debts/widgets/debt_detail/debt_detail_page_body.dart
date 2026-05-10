import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Cuerpo del detalle según estado de carga y datos.
class DebtDetailPageBody extends GetView<DebtDetailController> {
  const DebtDetailPageBody({super.key, required this.showAbonoFab});

  final bool showAbonoFab;

  @override
  Widget build(BuildContext context) {
    if (controller.loading.value) {
      return const DebtDetailLoadingView();
    }
    final d = controller.debt.value;
    if (d == null) {
      return const DebtDetailNotFoundView();
    }
    return DebtDetailScrollContent(
      controller: controller,
      debt: d,
      showAbonoFab: showAbonoFab,
    );
  }
}
