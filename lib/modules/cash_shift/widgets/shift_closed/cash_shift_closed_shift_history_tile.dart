import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila de historial de un turno cerrado (mobile, web cerrada y sidebar web abierta).
class CashShiftClosedShiftHistoryTile extends StatelessWidget {
  const CashShiftClosedShiftHistoryTile({
    super.key,
    required this.shift,
    this.compact = false,
    this.onTap,
  });

  final CashShiftModel shift;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final closed = shift.closedAt;
    final dateLabel = closed != null
        ? formatDayMonthAbbrYearEs(closed)
        : shift.id;
    final operatorRaw = shift.closedByName?.trim();
    final operator = operatorRaw != null && operatorRaw.isNotEmpty
        ? operatorRaw
        : shift.openedByName.trim().isEmpty
        ? 'Operador'
        : shift.openedByName.trim();
    final totalVariance =
        shift.variances.values.fold<int>(0, (sum, value) => sum + value);
    final badge = CashShiftReportDisplayUtils.varianceBadge(totalVariance);
    final diffLabel = totalVariance == 0
        ? r'$0'
        : totalVariance > 0
        ? '+${totalVariance.toCOP}'
        : totalVariance.toCOP;

    final padding = compact
        ? const EdgeInsets.only(bottom: 8)
        : const EdgeInsets.only(bottom: 12);
    final tilePadding = compact
        ? EdgeInsets.zero
        : const EdgeInsets.all(12);

    return Padding(
      padding: padding,
      child: Material(
        color: compact
            ? AppDesignColors.surface
            : AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(compact ? 8 : 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: tilePadding,
            decoration: compact
                ? null
                : BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
            child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLabel,
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Cajero: $operator',
                    style: AppDesignTextStyles.regularInter14(
                      compact
                          ? AppDesignColors.onSurfaceVariant
                          : AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Diferencia: $diffLabel',
                      style: AppDesignTextStyles.regularInter14(
                        AppDesignColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 10,
                    vertical: compact ? 2 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: badge.$2,
                    borderRadius: BorderRadius.circular(compact ? 12 : 20),
                  ),
                  child: Text(
                    badge.$1,
                    style: AppDesignTextStyles.semiboldInter11(badge.$3),
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 6),
                  Text(
                    diffLabel,
                    style: AppDesignTextStyles.semiboldInter14(badge.$3),
                  ),
                ],
              ],
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}
