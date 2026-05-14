import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_kpi_card.dart';

String _pctLabel(int? p) => p == null ? '—' : '$p %';

/// KPI «me deben», vista previa de fiados (más antiguos primero) y enlace a Deudores.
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        WeekSummaryKpiCard(
          label: 'Cuándo / cuánto me deben',
          subtitle: rows.isEmpty
              ? 'Snapshot actual: sin fiados abiertos con saldo'
              : 'Snapshot actual: todos los fiados abiertos con saldo. Orden: más antiguos primero. El % es sobre ventas del periodo.',
          amountCop: snapshot.totalOpenDebtsRemainingCop,
          headerPercentText: _pctLabel(
            ratioPercentOverSales(
              ventasTotalCop,
              snapshot.totalOpenDebtsRemainingCop,
            ),
          ),
          trailingIcon: Icons.person_search_outlined,
        ),
        if (rows.isNotEmpty)
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final r in rows)
                    ListTile(
                      dense: true,
                      title: Text(
                        r.debtorName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        formatDebtPaymentRowStamp(r.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Text(
                        r.remainingCop.toCOP,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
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
