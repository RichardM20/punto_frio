import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de un retiro en historial de disposiciones.
class OwnerProfitWithdrawalCard extends StatelessWidget {
  const OwnerProfitWithdrawalCard({super.key, required this.record});

  final OwnerProfitWithdrawalRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stamp = record.createdAt != null
        ? formatShortDateTime(record.createdAt!)
        : '—';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Retiro · ${record.calendarMonthKey}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  record.amountCop.toCOP,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Text(
              '${record.financialAccountName} · $stamp',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              'Por ${record.performedByName}',
              style: theme.textTheme.bodySmall,
            ),
            if (record.note != null)
              Text(
                record.note!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
