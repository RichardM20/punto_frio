/// Clave civil `YYYY-MM` para disposición mensual de ganancia del dueño.
///
/// Usar con rango **[startInclusive, endExclusive)** del selector en **Mes**
/// (primer día del mes civil).
String calendarMonthKeyFromMonthRangeStart(DateTime rangeStartInclusive) {
  final y = rangeStartInclusive.year;
  final m = rangeStartInclusive.month;
  return '$y-${m.toString().padLeft(2, '0')}';
}

/// Id determinístico `{userId}_{calendarMonthKey}` en retiros / reinversiones.
String ownerProfitDispositionDocId(String userId, String calendarMonthKey) {
  return '${userId.trim()}_$calendarMonthKey';
}
