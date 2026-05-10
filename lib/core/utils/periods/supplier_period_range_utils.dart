import 'package:flutter/material.dart' show DateTimeRange;

import 'package:punto_frio_donde_angel/data/models/supplier/supplier_period_filter.dart';

/// Rango **[startInclusive, endExclusive)** para consultas de movimientos por periodo.
///
/// Alineado con [PeriodSelector] / detalle proveedor: día = medianoche del ancla →
/// medianoche del día siguiente; semana = lun–dom (fin exclusivo lunes siguiente);
/// mes = primer día → primer día del mes siguiente.
(DateTime, DateTime) supplierRangeForFilter(
  PeriodFilter filter, {
  required DateTime anchor,
}) {
  final dayOnly = DateTime(anchor.year, anchor.month, anchor.day);
  switch (filter) {
    case PeriodFilter.day:
      return (dayOnly, dayOnly.add(const Duration(days: 1)));
    case PeriodFilter.week:
      final monday = dayOnly.subtract(Duration(days: dayOnly.weekday - 1));
      return (monday, monday.add(const Duration(days: 7)));
    case PeriodFilter.month:
      final start = DateTime(anchor.year, anchor.month, 1);
      final end = DateTime(anchor.year, anchor.month + 1, 1);
      return (start, end);
  }
}

DateTimeRange<DateTime> initialDayRange() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final range = DateTimeRange(
    start: today,
    end: today.add(const Duration(days: 1)),
  );
  return range;
}
