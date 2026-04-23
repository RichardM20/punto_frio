import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_detail/debt_detail_product_line_tile.dart';

/// Abre la hoja con el listado completo de productos fiados.
///
/// Incluye botón fijo "Cerrar" en [RoundedDraggableSheetShell.footer] para
/// mantener la acción disponible sin depender del scroll del listado.
void openDebtDetailAllLinesSheet({
  required BuildContext context,
  required List<DebtLineModel> lines,
  required DateTime debtCreatedAt,
}) {
  Get.bottomSheet<void>(
    Builder(
      builder: (context) {
        final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
        return RoundedDraggableSheetShell(
          maxHeight: maxHeight,
          title: 'Productos',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              for (final line in lines)
                DebtDetailProductLineTile(
                  line: line,
                  subtitle: debtDetailLineSubtitle(line, debtCreatedAt),
                ),
            ],
          ),
          footer: PrimaryButton(
            label: 'Cerrar',
            icon: Icons.close,
            onPressed: Get.back,
          ),
        );
      },
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}
