import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/actions/open_week_summary_metric_help.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';

/// Cuadro compacto de KPI con monto y botón de ayuda.
class WeekSummaryMetricTile extends StatelessWidget {
  const WeekSummaryMetricTile({
    super.key,
    required this.def,
    required this.value,
    this.compact = true,
  });

  final WeekSummaryMetricDef def;
  final WeekSummaryMetricValue value;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(value.variant, def.accentColor);
    final isInverse =
        value.variant == WeekSummaryMetricTileVariant.highlight ||
        value.variant == WeekSummaryMetricTileVariant.accentPrimary;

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
      label:
          '${def.shortLabel}. ${value.amountCop.toCOP}'
          '${value.percentOverSales != null ? '. ${weekSummaryPctLabel(value.percentOverSales)} sobre ventas' : ''}',
      child: ClipRRect(
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: style.bg,
            border: Border.all(color: style.borderColor, width: 1),
            boxShadow: style.shadows,
          ),
          child: Stack(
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
                padding: EdgeInsets.all(12),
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
                          onPressed: () => openWeekSummaryMetricHelp(
                            context,
                            metricId: def.id,
                          ),
                          inverse: isInverse,
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 8 : 10),
                    Text(
                      def.shortLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppDesignTextStyles.semiboldInter13(labelColor),
                    ),
                    const Spacer(),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value.amountCop.toCOP,
                        maxLines: 1,
                        style: (compact
                            ? AppDesignTextStyles.extraBoldManrope22
                            : AppDesignTextStyles
                                  .extraBoldManrope26)(amountColor),
                      ),
                    ),
                    if (value.hintText != null &&
                        value.hintText!.isNotEmpty) ...[
                      SizedBox(height: compact ? 6 : 8),
                      _HintChip(
                        text: value.hintText!,
                        accent: value.percentUseErrorColor
                            ? AppDesignColors.error
                            : def.accentColor,
                        inverse: isInverse,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    final fg = inverse ? styleOnInverse(accent) : accent;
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

  Color styleOnInverse(Color accent) =>
      AppDesignColors.onPrimary.withValues(alpha: 0.9);
}

({Color bg, Color onBg, Color borderColor, List<BoxShadow> shadows})
_resolveStyle(WeekSummaryMetricTileVariant variant, Color accent) {
  return switch (variant) {
    WeekSummaryMetricTileVariant.highlight => (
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
    WeekSummaryMetricTileVariant.reparto => (
      bg: AppDesignColors.primarySurface.withValues(alpha: 0.45),
      onBg: AppDesignColors.primaryDark,
      borderColor: accent.withValues(alpha: 0.2),
      shadows: [
        BoxShadow(
          offset: const Offset(0, 4),
          blurRadius: 12,
          color: AppDesignColors.primary.withValues(alpha: 0.1),
        ),
      ],
    ),
    WeekSummaryMetricTileVariant.accentPrimary => (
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
    WeekSummaryMetricTileVariant.normal => (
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
