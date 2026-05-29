import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';

/// Fila fija «Total a cobrar» con monto en verde.
class SalesTotalDueRow extends GetView<SalesController> {
  const SalesTotalDueRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Total a cobrar',
              style: AppDesignTextStyles.boldInter14(
                AppDesignColors.onSurface,
              ).copyWith(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              controller.total.toCOP,
              style: AppDesignTextStyles.boldInter14(
                AppDesignColors.success,
              ).copyWith(fontSize: 26, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
