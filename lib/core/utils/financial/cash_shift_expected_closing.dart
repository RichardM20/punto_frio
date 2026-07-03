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
  final keys = <String>{...expectedClosing.keys, ...countedClosing.keys};
  return {
    for (final key in keys)
      key: (countedClosing[key] ?? 0) - (expectedClosing[key] ?? 0),
  };
}

/// Diferencia neta del arqueo de efectivo (solo [arqueoAccountIds] del turno).
int cashShiftArqueoNetVarianceCop({
  required Map<String, int> variances,
  required Set<String> arqueoAccountIds,
}) {
  var total = 0;
  for (final accountId in arqueoAccountIds) {
    total += variances[accountId] ?? 0;
  }
  return total;
}

/// True si el arqueo de efectivo tiene diferencia neta distinta de cero.
bool cashShiftArqueoVariancesRequireNotes({
  required Map<String, int> variances,
  required Set<String> arqueoAccountIds,
}) {
  return cashShiftArqueoNetVarianceCop(
        variances: variances,
        arqueoAccountIds: arqueoAccountIds,
      ) !=
      0;
}

/// Mapa de diferencias solo para cuentas arqueadas al persistir el cierre.
///
/// Excluye caja mayor y otras cuentas del ledger que no participan en el conteo físico.
Map<String, int> filterVariancesForArqueoPersist({
  required Map<String, int> variances,
  required Set<String> arqueoAccountIds,
}) {
  return {
    for (final accountId in arqueoAccountIds)
      accountId: variances[accountId] ?? 0,
  };
}

/// True si el cierre exige nota (arqueo o conciliación bancaria con diferencia).
bool cashShiftCloseRequiresNotes({
  required Map<String, int> variances,
  required Set<String> arqueoAccountIds,
  int? bankVarianceCop,
}) {
  if (cashShiftArqueoVariancesRequireNotes(
    variances: variances,
    arqueoAccountIds: arqueoAccountIds,
  )) {
    return true;
  }
  return bankVarianceCop != null && bankVarianceCop != 0;
}
