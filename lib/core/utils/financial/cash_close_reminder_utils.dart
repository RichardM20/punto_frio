/// Mensaje cuando el dueño intenta usar medianoche (00:00) como hora del aviso.
const cashCloseReminderMidnightNotAllowedMessage =
    'No puedes usar 12:00 a. m. Usa 11:59 p. m. si cierras a medianoche.';

/// `true` si [hour]:[minute] es exactamente medianoche (00:00).
bool isCashCloseReminderMidnight({required int hour, required int minute}) {
  final h = hour.clamp(0, 23);
  final m = minute.clamp(0, 59);
  return h == 0 && m == 0;
}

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
///
/// Medianoche (00:00) se corrige a 23:59 al cargar prefs legacy (evita aviso todo el día).
(int hour, int minute) normalizeCashCloseReminderTime({
  required int hour,
  required int minute,
}) {
  final h = hour.clamp(0, 23);
  final m = minute.clamp(0, 59);
  if (h == 0 && m == 0) return (23, 59);
  return (h, m);
}
