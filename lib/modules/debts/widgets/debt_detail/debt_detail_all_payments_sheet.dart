import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_payment_history_tile.dart';

/// Abre la hoja con el historial completo de abonos.
///
/// Se usa desde "Ver más" del detalle para complementar la vista previa de 3
/// ítems en pantalla principal. El cierre queda fijo en el footer.
void openDebtDetailAllPaymentsSheet({
  required BuildContext context,
  required List<DebtPaymentModel> payments,
}) {
  Get.bottomSheet<void>(
    Builder(
      builder: (context) {
        final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
        return RoundedDraggableSheetShell(
          maxHeight: maxHeight,
          title: 'Historial de abonos',
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: payments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => DebtDetailPaymentHistoryTile(
              payment: payments[index],
              showBottomDivider: false,
            ),
          ),
          footer: PrimaryButton(
            label: 'Cerrar',
            icon: Icons.close,
            onPressed: () => Get.back<void>(),
          ),
        );
      },
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}
