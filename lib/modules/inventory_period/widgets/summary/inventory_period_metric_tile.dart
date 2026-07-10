import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/actions/open_inventory_period_metric_help.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/utils/inventory_period_metric_definitions.dart';

/// Cuadro compacto de KPI del arqueo con ayuda.
class InventoryPeriodMetricTile extends StatelessWidget {
  const InventoryPeriodMetricTile({
    super.key,
    required this.def,
    required this.value,
    this.compact = true,
  });

  final InventoryPeriodMetricDef def;
  final InventoryPeriodMetricValue value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isAccent =
        value.variant == InventoryPeriodMetricTileVariant.accent ||
        value.variant == InventoryPeriodMetricTileVariant.highlight;
    final bg = isAccent ? AppDesignColors.primary : AppDesignColors.surface;
    final onBg = isAccent ? AppDesignColors.onPrimary : AppDesignColors.onSurface;
    final border = isAccent
        ? AppDesignColors.primary
        : AppDesignColors.outlineVariant.withValues(alpha: 0.7);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(def.icon, size: 20, color: isAccent ? onBg : def.accentColor),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(
                      Icons.help_outline,
                      size: 16,
                      color: isAccent ? onBg : AppDesignColors.primary,
                    ),
                    onPressed: () => openInventoryPeriodMetricHelp(
                      context,
                      metricId: def.id,
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 6 : 8),
              Text(
                def.shortLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppDesignTextStyles.semiboldInter13(onBg),
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _formatAmount(value),
                  style: (compact
                          ? AppDesignTextStyles.extraBoldManrope22
                          : AppDesignTextStyles.extraBoldManrope26)(
                    value.amountUsePrimaryColor && !isAccent
                        ? AppDesignColors.primary
                        : onBg,
                  ),
                ),
              ),
              if (value.hintText != null && value.hintText!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  value.hintText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTextStyles.regularInter11(
                    isAccent
                        ? onBg.withValues(alpha: 0.85)
                        : AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatAmount(InventoryPeriodMetricValue value) {
    return switch (value.id) {
      InventoryPeriodMetricId.days ||
      InventoryPeriodMetricId.purchases ||
      InventoryPeriodMetricId.unitsSold => '${value.amountCop}',
      _ => value.amountCop.toCOP,
    };
  }
}
