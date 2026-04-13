import 'package:intl/intl.dart';

/// Hora corta para listados (ej. `08:35 AM`).
String formatHourAmPm(DateTime date) {
  return DateFormat('hh:mm a').format(date);
}

/// Fecha y hora corta para tarjetas de historial (ej. `13/04/2026 · 08:35 AM`).
String formatShortDateTime(DateTime date) {
  return DateFormat('dd/MM/yyyy · hh:mm a').format(date);
}
