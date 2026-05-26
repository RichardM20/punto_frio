import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_period_filter.dart';

/// Infiere Día / Semana / Mes a partir de un rango con [DateTimeRange.end] exclusivo.
PeriodFilter inferPeriodFilterFromRange(DateTimeRange rangeExclusiveEnd) {
  final start = DateTime(
    rangeExclusiveEnd.start.year,
    rangeExclusiveEnd.start.month,
    rangeExclusiveEnd.start.day,
  );
  final endInclusive = rangeExclusiveEnd.end.subtract(const Duration(days: 1));
  final days = endInclusive.difference(start).inDays + 1;
  if (days <= 1) return PeriodFilter.day;
  if (days <= 7) return PeriodFilter.week;
  return PeriodFilter.month;
}
