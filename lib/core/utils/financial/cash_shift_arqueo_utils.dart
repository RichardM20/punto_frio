/// Arma el mapa de cierre: efectivo contado por el usuario; bancos = esperado ledger.
///
/// Solo las cuentas en [ledgerMirroredAccountIds] (p. ej. banco del turno) copian el
/// esperado del ledger. No incluir caja mayor u otras cuentas con neto ledger negativo.
Map<String, int> buildCashShiftCountedClosing({
  required Map<String, int> cashCountedByAccountId,
  required Map<String, int> expectedClosingByAccountId,
  required Set<String> cashAccountIds,
  Set<String> ledgerMirroredAccountIds = const {},
}) {
  final result = Map<String, int>.from(cashCountedByAccountId);
  for (final accountId in ledgerMirroredAccountIds) {
    final expected = expectedClosingByAccountId[accountId];
    if (expected != null) {
      result[accountId] = expected;
    }
  }
  return result;
}
