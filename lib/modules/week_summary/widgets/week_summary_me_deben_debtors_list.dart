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
    return Column(
      children: [
        for (final r in rows)
          ListTile(
            dense: true,
            title: Text(
              r.debtorName,
              style: AppDesignTextStyles.semiboldInter14(),
            ),
            subtitle: Text(
              formatDebtPaymentRowStamp(r.createdAt),
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            trailing: Text(
              r.remainingCop.toCOP,
              style: AppDesignTextStyles.boldInter14(),
            ),
          ),
      ],
    );
  }
}
