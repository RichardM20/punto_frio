import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';

/// Monto COP con signo para movimientos del reporte Z (ej. `-$32.000`, `$0`).
String formatSignedMovementCop(int amountCop) {
  if (amountCop == 0) return 0.toCOP;
  if (amountCop < 0) return '-${amountCop.abs().toCOP}';
  return amountCop.toCOP;
}

/// Diferencia de arqueo con signo (ej. `$0`, `-$15.000`).
String formatCashShiftVarianceDifferenceCop(int varianceCop) {
  if (varianceCop == 0) return 0.toCOP;
  if (varianceCop < 0) return '-${varianceCop.abs().toCOP}';
  return varianceCop.toCOP;
}

/// Monto COP con prefijo explícito `+`/`-` (PDF y resúmenes técnicos).
String formatSignedCopWithPrefix(int amountCop) {
  if (amountCop == 0) return 0.toCOP;
  final prefix = amountCop > 0 ? '+' : '-';
  return '$prefix${amountCop.abs().toCOP}';
}
