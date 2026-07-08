import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/actions/open_week_summary_metric_help.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';

/// Tarjeta grande de reparto sugerido (vista web).
class WeekSummaryRepartoCardWeb extends StatelessWidget {
  const WeekSummaryRepartoCardWeb({
    super.key,
    required this.metricId,
    required this.value,
    required this.badgeLabel,
    required this.icon,
    required this.iconBg,
    required this.amountColor,
  });

  final WeekSummaryMetricId metricId;
  final WeekSummaryMetricValue value;
  final String badgeLabel;
  final IconData icon;
  final Color iconBg;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    final def = kWeekSummaryMetricDefs[metricId]!;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppDesignColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            color: AppDesignColors.onSurface.withValues(alpha: 0.04),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -32,
            right: -32,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: iconBg.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: AppDesignColors.onPrimary),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesignColors.primaryExtraLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeLabel,
                        style: AppDesignTextStyles.semiboldInter11(
                          AppDesignColors.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.help_outline, size: 20),
                      tooltip: 'Más información',
                      onPressed: () => openWeekSummaryMetricHelp(
                        context,
                        metricId: metricId,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  def.helpTitle,
                  style: AppDesignTextStyles.semiboldInter16(
                    AppDesignColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  def.repartoShortDescription ?? def.helpBody,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Total sugerido: ',
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceMuted,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        value.amountCop.toCOP,
                        style: AppDesignTextStyles.extraBoldManrope26(
                          amountColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
