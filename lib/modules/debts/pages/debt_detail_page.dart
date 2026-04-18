import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debt_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail_summary_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_line_list_tile_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_payment_list_tile_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/register_debt_payment_sheet.dart';

/// Detalle de una deuda: resumen, líneas, historial de abonos y registro de abono.
class DebtDetailPage extends GetView<DebtDetailController> {
  const DebtDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de deuda')),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final d = controller.debt.value;
        if (d == null) {
          return const Center(child: Text('Deuda no encontrada.'));
        }
        return RefreshIndicator(
          onRefresh: () => controller.refreshDetails(showLoadingOverlay: false),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DebtDetailSummaryCard(debt: d),
                if (d.status == DebtStatus.open && d.remainingAmountCop > 0) ...[
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Registrar abono',
                    icon: Icons.payments,
                    onPressed: () =>
                        openRegisterDebtPaymentSheet(context, controller),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Productos fiados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...controller.lines.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: DebtLineListTileCard(line: l),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Historial de abonos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (controller.payments.isEmpty)
                  const Text('Aún no hay abonos.'),
                ...controller.payments.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: DebtPaymentListTileCard(payment: p),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
