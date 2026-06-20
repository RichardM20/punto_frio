/// Si debe mostrarse el banner de recordatorio en inventario (web).
bool shouldShowCashCloseReminderBanner({
  required bool hasOpenShift,
  required bool isShiftOverdue,
  required bool reminderEnabled,
  required int reminderHour,
  required int reminderMinute,
  DateTime? now,
}) {
  if (!hasOpenShift) return false;
  if (isShiftOverdue) return true;
  if (!reminderEnabled) return false;
  final current = now ?? DateTime.now();
  final reminderTotal = reminderHour * 60 + reminderMinute;
  final nowTotal = current.hour * 60 + current.minute;
  return nowTotal >= reminderTotal;
}

/// Normaliza hora/minuto del recordatorio (0–23 / 0–59).
(int hour, int minute) normalizeCashCloseReminderTime({
  required int hour,
  required int minute,
}) {
  final h = hour.clamp(0, 23);
  final m = minute.clamp(0, 59);
  return (h, m);
}
