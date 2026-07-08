import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/actions/open_week_summary_metric_help.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_metric_tile.dart';

/// Fila de rentabilidad web: margen bruto, gastos, margen neto + tarjeta acento de inversión.
class WeekSummaryWebRentabilityRow extends StatelessWidget {
  const WeekSummaryWebRentabilityRow({
    super.key,
    required this.snapshot,
    required this.valuesById,
  });

  final WeekSummarySnapshot snapshot;
  final Map<WeekSummaryMetricId, WeekSummaryMetricValue> valuesById;

  @override
  Widget build(BuildContext context) {
    final v = snapshot.totalVentasCop;
    final pctBruto = ratioPercentOverSales(v, snapshot.margenBrutoCop);
    final pctGastos = ratioPercentOverSales(v, snapshot.gastosOperativosCop);
    final pctNeto = ratioPercentOverSales(v, snapshot.margenNetoCop);
    final inversion = valuesById[WeekSummaryMetricId.inversion]!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cross = constraints.maxWidth >= 900 ? 4 : 2;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: cross,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: cross == 4 ? 1.35 : 1.15,
          children: [
            _RentabilityTile(
              label: kWeekSummaryMetricDefs[WeekSummaryMetricId.margenBruto]!
                  .shortLabel,
              metricId: WeekSummaryMetricId.margenBruto,
              amountCop: snapshot.margenBrutoCop,
              hint: weekSummaryPctHint(pctBruto),
              progressPercent: pctBruto,
            ),
            _RentabilityTile(
              label: kWeekSummaryMetricDefs[WeekSummaryMetricId.gastos]!
                  .shortLabel,
              metricId: WeekSummaryMetricId.gastos,
              amountCop: snapshot.gastosOperativosCop,
              hint: weekSummaryPctHint(pctGastos),
            ),
            _RentabilityTile(
              label: kWeekSummaryMetricDefs[WeekSummaryMetricId.margenNeto]!
                  .shortLabel,
              metricId: WeekSummaryMetricId.margenNeto,
              amountCop: snapshot.margenNetoCop,
              hint: weekSummaryPctHint(pctNeto),
              amountColor: AppDesignColors.primary,
            ),
            WeekSummaryMetricTile(
              def: kWeekSummaryMetricDefs[WeekSummaryMetricId.inversion]!,
              value: inversion.copyWithAccent(),
              compact: false,
            ),
          ],
        );
      },
    );
  }
}

class _RentabilityTile extends StatelessWidget {
  const _RentabilityTile({
    required this.label,
    required this.metricId,
    required this.amountCop,
    required this.hint,
    this.progressPercent,
    this.amountColor,
  });

  final String label;
  final WeekSummaryMetricId metricId;
  final int amountCop;
  final String hint;
  final int? progressPercent;
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppDesignColors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppDesignTextStyles.semiboldInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.help_outline, size: 18),
                  tooltip: 'Más información',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => openWeekSummaryMetricHelp(
                    context,
                    metricId: metricId,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              amountCop.toCOP,
              style: AppDesignTextStyles.extraBoldManrope22(
                amountColor ?? AppDesignColors.onSurface,
              ),
            ),
            if (hint.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                hint,
                style: AppDesignTextStyles.regularInter11(
                  AppDesignColors.onSurfaceMuted,
                ),
              ),
            ],
            if (progressPercent != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (progressPercent!.clamp(0, 100)) / 100,
                  minHeight: 6,
                  backgroundColor: AppDesignColors.surfaceContainerLow,
                  color: AppDesignColors.secondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

extension on WeekSummaryMetricValue {
  WeekSummaryMetricValue copyWithAccent() {
    return WeekSummaryMetricValue(
      id: id,
      amountCop: amountCop,
      percentOverSales: percentOverSales,
      hintText: hintText,
      variant: WeekSummaryMetricTileVariant.accentPrimary,
      percentUseErrorColor: percentUseErrorColor,
      amountUsePrimaryColor: amountUsePrimaryColor,
    );
  }
}
