/// Turno abierto cuya [openedAt] es anterior al inicio del día calendario actual.
bool isCashShiftOverdue({
  required DateTime? openedAt,
  DateTime? now,
}) {
  if (openedAt == null) return false;
  final reference = now ?? DateTime.now();
  final startOfToday = DateTime(reference.year, reference.month, reference.day);
  return openedAt.isBefore(startOfToday);
}
