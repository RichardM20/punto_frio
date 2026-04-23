import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debt_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_page_body.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/register_debt_payment_sheet.dart';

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

      final theme = Theme.of(context);
      final cs = theme.colorScheme;

      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        appBar: AppBar(
          title: const Text('Detalle de deuda'),
          elevation: 0,
          centerTitle: true,
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          iconTheme: IconThemeData(color: cs.onPrimary),
        ),
        floatingActionButton: showAbonoFab
            ? FloatingActionButton.extended(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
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
