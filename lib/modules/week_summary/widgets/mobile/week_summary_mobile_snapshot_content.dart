import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_empty_state.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_metrics_grid.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_owner_profit_disposition_card.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_section_title.dart';

/// Bloques de KPIs del resumen cuando hay snapshot (vista mobile).
class WeekSummaryMobileSnapshotContent extends StatelessWidget {
  const WeekSummaryMobileSnapshotContent({super.key, required this.props});

  final WeekSummaryBodyProps props;

  @override
  Widget build(BuildContext context) {
    final snapshot = props.snapshot;
    if (snapshot == null) return const WeekSummaryEmptyState();

    final valuesById = {
      for (final m in weekSummaryMetricValues(snapshot)) m.id: m,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        WeekSummaryMetricsGrid(
          metricIds: kWeekSummaryResumenMetricIds,
          valuesById: valuesById,
          crossAxisCount: 2,
        ),
        const WeekSummarySectionTitle(title: 'Rentabilidad del periodo'),
        WeekSummaryMetricsGrid(
          metricIds: kWeekSummaryRentabilityMetricIds,
          valuesById: valuesById,
          crossAxisCount: 2,
          mainAxisExtent: 162,
        ),
        const WeekSummarySectionTitle(
          title: 'Reparto sugerido del periodo',
          icon: Icons.pie_chart_outline,
        ),
        WeekSummaryMetricsGrid(
          metricIds: kWeekSummaryRepartoMetricIds,
          valuesById: valuesById,
          crossAxisCount: 2,
        ),
        if (props.showOwnerProfitDisposition)
          WeekSummaryOwnerProfitDispositionCard(
            calendarMonthKey: props.calendarMonthKey,
            dispositionStatus: props.dispositionStatus,
            monthFilterActive: props.monthFilterActive,
            canRecord: props.canRecordDisposition,
            dispositionLoading: props.dispositionLoading,
            dispositionSubmitting: props.dispositionSubmitting,
            onRecaudar: props.onRecaudar,
            onReinvertir: props.onReinvertir,
            onOpenHistory: props.onOpenHistory,
          ),
      ],
    );
  }
}
