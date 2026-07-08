import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_empty_state.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_disposition_section.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_kpi_row.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_rentability_row.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_reparto_section.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_section_title.dart';

/// Bloques de KPIs del resumen cuando hay snapshot (vista web).
class WeekSummaryWebSnapshotContent extends StatelessWidget {
  const WeekSummaryWebSnapshotContent({super.key, required this.props});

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
      spacing: 24,
      children: [
        WeekSummaryWebKpiRow(valuesById: valuesById),
        const WeekSummarySectionTitle(title: 'Rentabilidad del periodo'),
        WeekSummaryWebRentabilityRow(
          snapshot: snapshot,
          valuesById: valuesById,
        ),
        const WeekSummarySectionTitle(
          title: 'Reparto sugerido del periodo',
          icon: Icons.pie_chart_outline,
        ),
        WeekSummaryWebRepartoSection(valuesById: valuesById),
        WeekSummaryWebDispositionSection(
          calendarMonthKey: props.calendarMonthKey,
          dispositionStatus: props.dispositionStatus,
          monthFilterActive: props.monthFilterActive,
          canRecord: props.canRecordDisposition,
          dispositionLoading: props.dispositionLoading,
          dispositionSubmitting: props.dispositionSubmitting,
          onRecaudar: props.onRecaudar,
          onReinvertir: props.onReinvertir,
          onOpenHistory: props.onOpenHistory,
          visible: props.showOwnerProfitDisposition,
        ),
      ],
    );
  }
}
