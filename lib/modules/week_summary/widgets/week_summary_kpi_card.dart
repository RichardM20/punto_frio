import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Variante visual de tarjeta KPI (resumen semanal).
enum WeekSummaryKpiVariant {
  normal,
  highlight,
  reparto,
}

/// Tarjeta KPI con COP y % sobre ventas (texto ya formateado para el encabezado).
class WeekSummaryKpiCard extends StatelessWidget {
  const WeekSummaryKpiCard({
    super.key,
    required this.label,
    this.subtitle,
    required this.amountCop,
    this.headerPercentText,
    this.showHeaderPercent = true,
    this.trailingIcon,
    this.variant = WeekSummaryKpiVariant.normal,
    this.amountUsePrimaryColor = false,
    this.percentUseErrorColor = false,
  });

  final String label;
  final String? subtitle;
  final int amountCop;
  final String? headerPercentText;
  final bool showHeaderPercent;
  final IconData? trailingIcon;
  final WeekSummaryKpiVariant variant;
  final bool amountUsePrimaryColor;
  final bool percentUseErrorColor;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color onBg, Color borderColor, List<BoxShadow> shadows) =
        switch (variant) {
      WeekSummaryKpiVariant.highlight => (
          AppDesignColors.primaryLight,
          AppDesignColors.primaryDark,
          AppDesignColors.primary.withValues(alpha: 0.12),
          [
            BoxShadow(
              offset: const Offset(0, 4),
              blurRadius: 12,
              color: AppDesignColors.onSurface.withValues(alpha: 0.08),
            ),
          ],
        ),
      WeekSummaryKpiVariant.reparto => (
          AppDesignColors.surfaceContainerLow,
          AppDesignColors.onSurface,
          AppDesignColors.outlineVariant,
          [
            BoxShadow(
              offset: const Offset(0, 2),
              blurRadius: 8,
              color: AppDesignColors.onSurface.withValues(alpha: 0.04),
            ),
          ],
        ),
      WeekSummaryKpiVariant.normal => (
          AppDesignColors.surface,
          AppDesignColors.onSurface,
          AppDesignColors.outlineVariant,
          [
            BoxShadow(
              offset: const Offset(0, 4),
              blurRadius: 12,
              color: AppDesignColors.onSurface.withValues(alpha: 0.05),
            ),
          ],
        ),
    };

    final labelColor = variant == WeekSummaryKpiVariant.highlight
        ? onBg.withValues(alpha: 0.9)
        : AppDesignColors.onSurfaceVariant;
    final amountColor = variant == WeekSummaryKpiVariant.highlight
        ? onBg
        : (amountUsePrimaryColor ? AppDesignColors.primary : onBg);
    final pctColor = percentUseErrorColor
        ? AppDesignColors.error
        : onBg;

    final semanticsLabel = _buildSemanticsLabel();

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
          boxShadow: shadows,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppDesignTextStyles.semiboldInter14(labelColor),
                  ),
                ),
                if (showHeaderPercent && headerPercentText != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      headerPercentText!,
                      style: AppDesignTextStyles.boldInter14(pctColor),
                    ),
                  ),
                if (trailingIcon != null)
                  ExcludeSemantics(
                    child: Icon(
                      trailingIcon,
                      size: 22,
                      color: variant == WeekSummaryKpiVariant.highlight
                          ? onBg.withValues(alpha: 0.85)
                          : AppDesignColors.primary,
                    ),
                  ),
              ],
            ),
            Text(
              amountCop.toCOP,
              style: AppDesignTextStyles.extraBoldManrope26(amountColor),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: AppDesignTextStyles.regularInter12(
                  variant == WeekSummaryKpiVariant.highlight
                      ? onBg.withValues(alpha: 0.85)
                      : AppDesignColors.onSurfaceVariant,
                ).copyWith(
                  height: 1.3,
                  fontStyle: subtitle!.contains('Según')
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
              ),
          ],
        ),
      ),
    ),
    );
  }

  String _buildSemanticsLabel() {
    final b = StringBuffer(label);
    if (subtitle != null && subtitle!.trim().isNotEmpty) {
      b.write('. ${subtitle!.trim()}');
    }
    b.write('. Monto ${amountCop.toCOP}');
    if (showHeaderPercent && headerPercentText != null) {
      b.write('. Porcentaje sobre ventas del periodo: $headerPercentText');
    }
    return b.toString();
  }
}
