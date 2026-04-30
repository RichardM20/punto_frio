import 'package:punto_frio_donde_angel/data/models/supplier_period_filter.dart';

/// Retorna el rango `[inicio, fin)` para el filtro `Día/Semana/Mes`.
///
/// Se usa para consultas Firestore por periodo de movimientos de proveedor.
(DateTime, DateTime) supplierRangeForFilter(
  SupplierPeriodFilter filter, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final startOfToday = DateTime(current.year, current.month, current.day);

  switch (filter) {
    case SupplierPeriodFilter.day:
      return (startOfToday, startOfToday.add(const Duration(days: 1)));
    case SupplierPeriodFilter.week:
      final weekday = startOfToday.weekday;
      final start = startOfToday.subtract(Duration(days: weekday - 1));
      return (start, start.add(const Duration(days: 7)));
    case SupplierPeriodFilter.month:
      final start = DateTime(current.year, current.month, 1);
      final end = current.month == 12
          ? DateTime(current.year + 1, 1, 1)
          : DateTime(current.year, current.month + 1, 1);
      return (start, end);
  }
}
