import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tile de historial de arqueos cerrados.
class InventoryPeriodHistoryTile extends StatelessWidget {
  const InventoryPeriodHistoryTile({
    super.key,
    required this.period,
    required this.onTap,
    this.compact = false,
  });

  final InventoryPeriodModel period;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final closed = period.closedAt;
    final label = closed != null
        ? formatShortDateTime(closed)
        : 'Cierre sin fecha';
    final subtitle =
        '${period.daysInPeriod} días · ${period.purchaseCount} compras · '
        'Utilidad ${period.netMarginCop.toCOP}';

    if (compact) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppDesignColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppDesignTextStyles.semiboldInter14(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppDesignTextStyles.regularInter12(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppDesignColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppDesignColors.surface,
      child: ListTile(
        onTap: onTap,
        title: Text(
          label,
          style: AppDesignTextStyles.semiboldInter14(AppDesignColors.onSurface),
        ),
        subtitle: Text(
          subtitle,
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
