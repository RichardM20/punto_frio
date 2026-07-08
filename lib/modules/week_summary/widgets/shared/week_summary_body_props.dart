import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Props compartidas entre cuerpos mobile y web del resumen semanal.
class WeekSummaryBodyProps {
  const WeekSummaryBodyProps({
    required this.snapshot,
    required this.showOwnerProfitDisposition,
    required this.calendarMonthKey,
    required this.dispositionStatus,
    required this.monthFilterActive,
    required this.canRecordDisposition,
    required this.dispositionLoading,
    required this.dispositionSubmitting,
    required this.onRecaudar,
    required this.onReinvertir,
    required this.onOpenHistory,
    required this.onPeriodChanged,
    required this.onPeriodGranularityChanged,
    required this.loading,
    required this.onRefresh,
  });

  final WeekSummarySnapshot? snapshot;
  final bool showOwnerProfitDisposition;
  final String? calendarMonthKey;
  final OwnerProfitDispositionStatus dispositionStatus;
  final bool monthFilterActive;
  final bool canRecordDisposition;
  final bool dispositionLoading;
  final bool dispositionSubmitting;
  final VoidCallback onRecaudar;
  final VoidCallback onReinvertir;
  final VoidCallback onOpenHistory;
  final void Function(DateTimeRange range) onPeriodChanged;
  final void Function(PeriodFilter filter) onPeriodGranularityChanged;
  final bool loading;
  final Future<void> Function() onRefresh;
}
