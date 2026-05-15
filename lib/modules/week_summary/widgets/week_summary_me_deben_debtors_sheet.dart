import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_me_deben_debtors_list.dart';

/// Abre la hoja con todos los fiados abiertos con saldo (complemento cuando hay más de
/// [kWeekSummaryMeDebenInlineMaxRows] en pantalla principal).
void openWeekSummaryMeDebenDebtorsSheet({
  required BuildContext context,
  required List<WeekSummaryDebtPreviewRow> rows,
  required int totalOpenDebtsRemainingCop,
}) {
  Get.bottomSheet<void>(
    Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
        return RoundedDraggableSheetShell(
          maxHeight: maxHeight,
          title: 'Fiados que me deben',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  'Total pendiente: ${totalOpenDebtsRemainingCop.toCOP} · '
                  '${rows.length} ${rows.length == 1 ? 'deudor' : 'deudores'}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              WeekSummaryMeDebenDebtorsList(rows: rows),
            ],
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
