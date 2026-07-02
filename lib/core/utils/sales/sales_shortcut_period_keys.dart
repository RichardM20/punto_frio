// Claves de periodo para cache local y respaldo Firestore de atajos de venta.

DateTime salesShortcutDateOnlyLocal(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// Clave `yyyyMMdd` para el día calendario local.
String salesShortcutDayKey(DateTime anchor) {
  final day = salesShortcutDateOnlyLocal(anchor);
  return _formatYyyyMmDd(day);
}

/// Clave `yyyyMMdd` del lunes de la semana que contiene [anchor].
String salesShortcutWeekKey(DateTime anchor) {
  final monday = salesShortcutWeekStart(anchor);
  return _formatYyyyMmDd(monday);
}

/// Lunes 00:00 local de la semana de [anchor].
DateTime salesShortcutWeekStart(DateTime anchor) {
  final dayOnly = salesShortcutDateOnlyLocal(anchor);
  return dayOnly.subtract(Duration(days: dayOnly.weekday - 1));
}

/// Rango semanal **[inicio, fin)** alineado con [PeriodSelector].
(DateTime startInclusive, DateTime endExclusive) salesShortcutWeekRange(
  DateTime anchor,
) {
  final monday = salesShortcutWeekStart(anchor);
  return (monday, monday.add(const Duration(days: 7)));
}

/// Rango diario **[inicio, fin)** para «hoy».
(DateTime startInclusive, DateTime endExclusive) salesShortcutDayRange(
  DateTime anchor,
) {
  final dayOnly = salesShortcutDateOnlyLocal(anchor);
  return (dayOnly, dayOnly.add(const Duration(days: 1)));
}

String _formatYyyyMmDd(DateTime day) {
  final y = day.year.toString();
  final m = day.month.toString().padLeft(2, '0');
  final d = day.day.toString().padLeft(2, '0');
  return '$y$m$d';
}
