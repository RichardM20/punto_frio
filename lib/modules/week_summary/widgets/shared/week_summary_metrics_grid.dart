import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_metric_tile.dart';

/// Grid de cuadros KPI con columnas configurables.
class WeekSummaryMetricsGrid extends StatelessWidget {
  const WeekSummaryMetricsGrid({
    super.key,
    required this.metricIds,
    required this.valuesById,
    required this.crossAxisCount,
    this.spacing = 12,
    this.mainAxisExtent = 156,
    this.childAspectRatio,
  });

  final List<WeekSummaryMetricId> metricIds;
  final Map<WeekSummaryMetricId, WeekSummaryMetricValue> valuesById;
  final int crossAxisCount;
  final double spacing;
  final double mainAxisExtent;
  final double? childAspectRatio;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: childAspectRatio != null
          ? SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: childAspectRatio!,
            )
          : SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              mainAxisExtent: mainAxisExtent,
            ),
      itemCount: metricIds.length,
      itemBuilder: (context, index) {
        final id = metricIds[index];
        final def = kWeekSummaryMetricDefs[id]!;
        final value = valuesById[id]!;
        return WeekSummaryMetricTile(def: def, value: value);
      },
    );
  }
}
