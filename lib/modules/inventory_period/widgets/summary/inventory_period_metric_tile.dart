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
    final isInverse =
        value.variant == InventoryPeriodMetricTileVariant.accent ||
        value.variant == InventoryPeriodMetricTileVariant.highlight;
    final style = _resolveStyle(value.variant, def.accentColor);

    final labelColor = isInverse
        ? style.onBg.withValues(alpha: 0.92)
        : AppDesignColors.onSurfaceStrong;
    final amountColor = isInverse
        ? style.onBg
        : (value.amountUsePrimaryColor
              ? AppDesignColors.primary
              : AppDesignColors.onSurface);

    return Semantics(
      container: true,
      label: '${def.shortLabel}. ${_formatAmount(value)}',
      child: ClipRRect(
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: style.bg,
            border: Border.all(color: style.borderColor),
            boxShadow: style.shadows,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -20,
                right: -20,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: def.accentColor.withValues(
                      alpha: isInverse ? 0.12 : 0.06,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MetricIconBadge(
                          icon: def.icon,
                          accent: def.accentColor,
                          inverse: isInverse,
                        ),
                        const Spacer(),
                        _HelpButton(
                          onPressed: () => openInventoryPeriodMetricHelp(
                            context,
                            metricId: def.id,
                          ),
                          inverse: isInverse,
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 8 : 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            def.shortLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppDesignTextStyles.semiboldInter13(
                              labelColor,
                            ),
                          ),
                          SizedBox(height: compact ? 4 : 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _formatAmount(value),
                              maxLines: 1,
                              style: (compact
                                      ? AppDesignTextStyles.extraBoldManrope22
                                      : AppDesignTextStyles.extraBoldManrope26)
                                  (amountColor),
                            ),
                          ),
                          if (value.hintText != null &&
                              value.hintText!.isNotEmpty) ...[
                            SizedBox(height: compact ? 4 : 6),
                            _HintChip(
                              text: value.hintText!,
                              accent: def.accentColor,
                              inverse: isInverse,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAmount(InventoryPeriodMetricValue value) {
    return switch (value.id) {
      InventoryPeriodMetricId.days ||
      InventoryPeriodMetricId.unitsSold => '${value.amountCop}',
      InventoryPeriodMetricId.purchases => value.amountCop.toCOP,
      _ => value.amountCop.toCOP,
    };
  }
}

class _MetricIconBadge extends StatelessWidget {
  const _MetricIconBadge({
    required this.icon,
    required this.accent,
    required this.inverse,
  });

  final IconData icon;
  final Color accent;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: inverse
            ? AppDesignColors.onPrimary.withValues(alpha: 0.16)
            : accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        size: 20,
        color: inverse ? AppDesignColors.onPrimary : accent,
      ),
    );
  }
}

class _HelpButton extends StatelessWidget {
  const _HelpButton({required this.onPressed, required this.inverse});

  final VoidCallback onPressed;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: inverse
          ? AppDesignColors.onPrimary.withValues(alpha: 0.14)
          : AppDesignColors.primaryExtraLight,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            Icons.help_outline,
            size: 16,
            color: inverse
                ? AppDesignColors.onPrimary
                : AppDesignColors.primary,
          ),
        ),
      ),
    );
  }
}

class _HintChip extends StatelessWidget {
  const _HintChip({
    required this.text,
    required this.accent,
    required this.inverse,
  });

  final String text;
  final Color accent;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final fg = inverse
        ? AppDesignColors.onPrimary.withValues(alpha: 0.9)
        : accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: inverse
            ? AppDesignColors.onPrimary.withValues(alpha: 0.12)
            : accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppDesignTextStyles.semiboldInter11(fg),
      ),
    );
  }
}

({Color bg, Color onBg, Color borderColor, List<BoxShadow> shadows})
    _resolveStyle(InventoryPeriodMetricTileVariant variant, Color accent) {
  return switch (variant) {
    InventoryPeriodMetricTileVariant.highlight ||
    InventoryPeriodMetricTileVariant.accent => (
      bg: AppDesignColors.primary,
      onBg: AppDesignColors.onPrimary,
      borderColor: AppDesignColors.primary,
      shadows: [
        BoxShadow(
          offset: const Offset(0, 6),
          blurRadius: 16,
          color: AppDesignColors.primary.withValues(alpha: 0.28),
        ),
      ],
    ),
    InventoryPeriodMetricTileVariant.normal => (
      bg: AppDesignColors.surface,
      onBg: AppDesignColors.onSurface,
      borderColor: AppDesignColors.outlineVariant.withValues(alpha: 0.7),
      shadows: [
        BoxShadow(
          offset: const Offset(0, 4),
          blurRadius: 14,
          color: AppDesignColors.onSurface.withValues(alpha: 0.08),
        ),
        BoxShadow(
          offset: const Offset(0, 1),
          blurRadius: 3,
          color: AppDesignColors.onSurface.withValues(alpha: 0.04),
        ),
      ],
    ),
  };
}
