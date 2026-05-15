import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_kpi_card.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_me_deben_debtors_list.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_me_deben_debtors_sheet.dart';

String _pctLabel(int? p) => p == null ? '—' : '$p %';

/// KPI «me deben», hasta [kWeekSummaryMeDebenInlineMaxRows] filas en pantalla y hoja si hay más.
class WeekSummaryMeDebenSection extends StatelessWidget {
  const WeekSummaryMeDebenSection({
    super.key,
    required this.snapshot,
    required this.ventasTotalCop,
  });

  final WeekSummarySnapshot snapshot;
  final int ventasTotalCop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = snapshot.debtPreviewRows;
    final inlineRows = rows.take(kWeekSummaryMeDebenInlineMaxRows).toList();
    final hasMoreThanInline = rows.length > kWeekSummaryMeDebenInlineMaxRows;

    String subtitleForKpi() {
      if (rows.isEmpty) {
        return 'Sin fiados abiertos con saldo';
      }
      if (hasMoreThanInline) {
        return 'Total de ${rows.length} fiados con saldo. '
            'En pantalla: ${inlineRows.length} más antiguos. El % es sobre ventas del periodo.';
      }
      return 'Fiados abiertos con saldo. Orden: más antiguos primero. '
          'El % es sobre ventas del periodo.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        WeekSummaryKpiCard(
          label: 'Cuánto me deben',
          subtitle: subtitleForKpi(),
          amountCop: snapshot.totalOpenDebtsRemainingCop,
          headerPercentText: _pctLabel(
            ratioPercentOverSales(
              ventasTotalCop,
              snapshot.totalOpenDebtsRemainingCop,
            ),
          ),
          trailingIcon: Icons.person_search_outlined,
        ),
        if (inlineRows.isNotEmpty)
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: WeekSummaryMeDebenDebtorsList(rows: inlineRows),
            ),
          ),
        if (hasMoreThanInline)
          OutlinedPrimaryButton(
            label: 'Ver todos los deudores (${rows.length})',
            icon: Icons.list_alt_outlined,
            onPressed: () => openWeekSummaryMeDebenDebtorsSheet(
              context: context,
              rows: rows,
              totalOpenDebtsRemainingCop: snapshot.totalOpenDebtsRemainingCop,
            ),
          ),
        OutlinedPrimaryButton(
          label: 'Ver deudores',
          icon: Icons.groups_outlined,
          onPressed: () => Get.toNamed(Routes.DEBTS),
        ),
      ],
    );
  }
}
