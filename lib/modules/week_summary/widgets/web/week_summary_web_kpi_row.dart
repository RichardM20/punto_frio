import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_metric_tile.dart';

/// Fila de KPIs de resumen operativo (estilo Stitch, 4 columnas en ancho).
class WeekSummaryWebKpiRow extends StatelessWidget {
  const WeekSummaryWebKpiRow({
    super.key,
    required this.valuesById,
  });

  final Map<WeekSummaryMetricId, WeekSummaryMetricValue> valuesById;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cross = constraints.maxWidth >= 900 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cross,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: cross == 4 ? 1.35 : 1.2,
          ),
          itemCount: kWeekSummaryResumenMetricIds.length,
          itemBuilder: (context, index) {
            final id = kWeekSummaryResumenMetricIds[index];
            return WeekSummaryMetricTile(
              def: kWeekSummaryMetricDefs[id]!,
              value: valuesById[id]!,
              compact: false,
            );
          },
        );
      },
    );
  }
}
