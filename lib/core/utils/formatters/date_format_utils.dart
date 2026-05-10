import 'package:intl/intl.dart';

/// Hora corta para listados (ej. `08:35 AM`).
String formatHourAmPm(DateTime date) {
  return DateFormat('hh:mm a').format(date);
}

/// Fecha y hora corta para tarjetas de historial (ej. `13/04/2026 · 08:35 AM`).
String formatShortDateTime(DateTime date) {
  return DateFormat('dd/MM/yyyy · hh:mm a').format(date);
}

/// Marca de tiempo compacta para filas de abonos (ej. `20 oct · 09:15 a. m.`).
String formatDebtPaymentRowStamp(DateTime date) {
  return DateFormat('d MMM · hh:mm a', 'es').format(date);
}

/// Fecha acortada, nombre del dia, mes y año (ej. `Lun, 21 de Abril de 2026`).
/// en español.
String formatShortDateWithDayNameEs(DateTime date) {
  return DateFormat('EEEE, dd MMMM yyyy', 'es_ES').format(date);
}

/// Rótulo de un solo día para filtros tipo proveedor/gastos (ej. `lunes, 4 may 2026`).
String formatSupplierPeriodDayRangeLabel(DateTime dayStartLocal) {
  return DateFormat('EEEE, d MMM yyyy', 'es_ES').format(dayStartLocal);
}

/// Mes calendario (ej. `mayo 2026`).
String formatSupplierPeriodMonthRangeLabel(DateTime monthStartLocal) {
  return DateFormat('MMMM yyyy', 'es_ES').format(monthStartLocal);
}
