import 'package:intl/intl.dart';

/// Hora corta para listados (ej. `08:35 AM`).
String formatHourAmPm(DateTime date) {
  return DateFormat('hh:mm a').format(date);
}

/// Hora del recordatorio de cierre (ej. `10:00 p. m.`).
String formatReminderClockTimeEs({required int hour, required int minute}) {
  final stamp = DateFormat(
    'hh:mm a',
    'es',
  ).format(DateTime(2000, 1, 1, hour, minute)).toLowerCase();
  return stamp.replaceAll(' am', ' a. m.').replaceAll(' pm', ' p. m.');
}

/// Fecha y hora corta para tarjetas de historial (ej. `13/04/2026 · 08:35 AM`).
String formatShortDateTime(DateTime date) {
  return DateFormat('dd/MM/yyyy · hh:mm a').format(date);
}

/// Fecha y hora para PDFs sin locale `es` (ej. `12/01/2026, 03:30 PM`).
String formatPdfPaymentDateTime(DateTime date) {
  return DateFormat('dd/MM/yyyy, hh:mm a').format(date);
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

const List<String> _kMonthAbbrEsLower = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

const List<String> _kMonthNamesEs = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

/// Abreviatura de mes en español (`ene`…`dic` o `Ene`…`Dic` si [titleCase]).
String monthAbbrEs(int month, {bool titleCase = false}) {
  assert(month >= 1 && month <= 12);
  final abbr = _kMonthAbbrEsLower[month - 1];
  return titleCase ? '${abbr[0].toUpperCase()}${abbr.substring(1)}' : abbr;
}

/// Nombre completo del mes en español (ej. `Mayo`).
String monthNameEs(int month) {
  assert(month >= 1 && month <= 12);
  return _kMonthNamesEs[month - 1];
}

/// Día + mes abreviado + año (ej. `22 may 2026` o `22 May 2026`).
String formatDayMonthAbbrYearEs(DateTime date, {bool titleCase = false}) {
  return '${date.day} ${monthAbbrEs(date.month, titleCase: titleCase)} ${date.year}';
}

/// Día + mes abreviado (ej. `22 may`).
String formatDayMonthAbbrEs(DateTime date, {bool titleCase = false}) {
  return '${date.day} ${monthAbbrEs(date.month, titleCase: titleCase)}';
}

/// Día + mes abreviado + hora en español (ej. `16 jun, 8:00 a. m.`).
String formatDayMonthTimeAmPmEs(DateTime date) {
  final stamp = DateFormat('d MMM, hh:mm a', 'es').format(date).toLowerCase();
  return stamp.replaceAll(' am', ' a. m.').replaceAll(' pm', ' p. m.');
}

/// Igual que [formatDayMonthTimeAmPmEs] pero admite valor nulo.
String formatDayMonthTimeAmPmEsOrDash(DateTime? date) {
  if (date == null) return '-';
  return formatDayMonthTimeAmPmEs(date);
}
