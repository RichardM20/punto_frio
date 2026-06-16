/// Cálculo de saldos esperados y diferencias de arqueo para un turno.

/// Saldo esperado por cuenta al cierre.
///
/// Fase 2: replica [openingBalances]. Fase 3: agregará movimientos con `shift_id`
/// (ventas, compras, transferencias, etc.).
Map<String, int> computeCashShiftExpectedClosing({
  required Map<String, int> openingBalances,
}) {
  return Map<String, int>.from(openingBalances);
}

/// Diferencia contado − esperado por cuenta.
Map<String, int> computeCashShiftVariances({
  required Map<String, int> expectedClosing,
  required Map<String, int> countedClosing,
}) {
  final keys = <String>{
    ...expectedClosing.keys,
    ...countedClosing.keys,
  };
  return {
    for (final key in keys)
      key: (countedClosing[key] ?? 0) - (expectedClosing[key] ?? 0),
  };
}

bool cashShiftVariancesRequireNotes(Map<String, int> variances) {
  return variances.values.any((v) => v != 0);
}
