import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Máximo de fiados mostrados en el resumen principal; el resto va en hoja/modal.
const int kWeekSummaryMeDebenInlineMaxRows = 3;

/// Lista compacta de fiados abiertos (nombre, fecha, saldo pendiente).
class WeekSummaryMeDebenDebtorsList extends StatelessWidget {
  const WeekSummaryMeDebenDebtorsList({
    super.key,
    required this.rows,
  });

  final List<WeekSummaryDebtPreviewRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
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
    );
  }
}
