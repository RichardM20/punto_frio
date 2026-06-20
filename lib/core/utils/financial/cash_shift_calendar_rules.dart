import 'package:punto_frio_donde_angel/core/utils/formatters/date_format_utils.dart';

/// Fecha de cierre más reciente entre [closedAtValues] (ignora nulos).
DateTime? mostRecentCashShiftClosedAt(Iterable<DateTime?> closedAtValues) {
  DateTime? latest;
  for (final closed in closedAtValues) {
    if (closed == null) continue;
    if (latest == null || closed.isAfter(latest)) {
      latest = closed;
    }
  }
  return latest;
}

DateTime cashShiftCalendarDay(DateTime dateTime) =>
    DateTime(dateTime.year, dateTime.month, dateTime.day);

/// Cierre de turno vencido: se abrió en un día anterior al día del cierre.
bool isOverdueCashShiftClose({
  required DateTime? openedAt,
  required DateTime? closedAt,
}) {
  if (openedAt == null || closedAt == null) return false;
  return cashShiftCalendarDay(openedAt).isBefore(cashShiftCalendarDay(closedAt));
}

/// `true` si se puede abrir un nuevo turno según el último cierre.
///
/// - Cierre normal (mismo día de apertura y cierre): abrir al día siguiente.
/// - Cierre vencido (apertura en día anterior al cierre): abrir el mismo día del cierre.
bool canOpenCashShiftAfterLastClose({
  required DateTime? lastClosedAt,
  DateTime? lastClosedShiftOpenedAt,
  DateTime? now,
}) {
  if (lastClosedAt == null) return true;
  final today = cashShiftCalendarDay(now ?? DateTime.now());
  final lastCloseDay = cashShiftCalendarDay(lastClosedAt);

  if (today.isAfter(lastCloseDay)) return true;

  if (today == lastCloseDay) {
    return isOverdueCashShiftClose(
      openedAt: lastClosedShiftOpenedAt,
      closedAt: lastClosedAt,
    );
  }

  return false;
}

/// Mensaje cuando no se puede abrir por regla de día posterior al cierre.
String? cashShiftOpenBlockedMessage({
  required DateTime? lastClosedAt,
  DateTime? lastClosedShiftOpenedAt,
  DateTime? now,
}) {
  if (canOpenCashShiftAfterLastClose(
    lastClosedAt: lastClosedAt,
    lastClosedShiftOpenedAt: lastClosedShiftOpenedAt,
    now: now,
  )) {
    return null;
  }
  final lastCloseDay = cashShiftCalendarDay(lastClosedAt!);
  final eligibleDay = lastCloseDay.add(const Duration(days: 1));
  return 'Solo puedes abrir un nuevo turno a partir del '
      '${formatDayMonthAbbrYearEs(eligibleDay)}. '
      'El último cierre fue el ${formatDayMonthAbbrYearEs(lastCloseDay)}.';
}

/// `true` si el cierre puede ejecutarse hoy (no antes del día de apertura).
bool canCloseCashShiftOnCalendarDay({
  required DateTime? openedAt,
  DateTime? now,
}) {
  if (openedAt == null) return true;
  final today = cashShiftCalendarDay(now ?? DateTime.now());
  final openDay = cashShiftCalendarDay(openedAt);
  return !today.isBefore(openDay);
}

/// Mensaje cuando el cierre no cumple la regla de día calendario.
String? cashShiftCloseBlockedMessage({
  required DateTime? openedAt,
  DateTime? now,
}) {
  if (canCloseCashShiftOnCalendarDay(openedAt: openedAt, now: now)) {
    return null;
  }
  final openDay = cashShiftCalendarDay(openedAt!);
  return 'Este turno se abrió el ${formatDayMonthAbbrYearEs(openDay)}. '
      'No puedes cerrarlo antes de ese día calendario.';
}
