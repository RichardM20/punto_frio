import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Detalle de una deuda: resumen, líneas, historial de abonos y registro de abono.
class DebtDetailPage extends GetView<DebtDetailController> {
  const DebtDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = controller.loading.value;
      final d = controller.debt.value;
      final showAbonoFab =
          !loading &&
          d != null &&
          d.status == DebtStatus.open &&
          d.remainingAmountCop > 0;

      return Scaffold(
        backgroundColor: AppDesignColors.background,
        appBar: AppBar(
          title: const Text('Detalle de deuda'),
          elevation: 0,
          centerTitle: true,
          backgroundColor: AppDesignColors.primary,
          foregroundColor: AppDesignColors.onPrimary,
          iconTheme: IconThemeData(color: AppDesignColors.onPrimary),
        ),
        floatingActionButton: showAbonoFab
            ? FloatingActionButton.extended(
                backgroundColor: AppDesignColors.primary,
                foregroundColor: AppDesignColors.onPrimary,
                onPressed: openRegisterDebtPaymentSheet,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Registrar abono'),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        body: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: 480),
            child: DebtDetailPageBody(showAbonoFab: showAbonoFab),
          ),
        ),
      );
    });
  }
}
