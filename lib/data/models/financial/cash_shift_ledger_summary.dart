/// Línea de movimiento en el resumen de cierre de un turno.
class CashShiftLedgerLine {
  const CashShiftLedgerLine({
    required this.label,
    required this.signedAmountCop,
  });

  /// Etiqueta legible (ej. «+ Ventas», «- Gastos operativos»).
  final String label;

  /// Delta COP (+ ingreso a la cuenta, − egreso).
  final int signedAmountCop;
}

/// Movimientos y saldo esperado de una cuenta en el turno.
class CashShiftAccountLedger {
  const CashShiftAccountLedger({
    required this.accountId,
    required this.accountName,
    required this.lines,
  });

  final String accountId;
  final String accountName;
  final List<CashShiftLedgerLine> lines;

  int get expectedClosingCop =>
      lines.fold<int>(0, (sum, line) => sum + line.signedAmountCop);
}

/// Resumen agregado del turno para wizard de cierre y KPIs.
class CashShiftLedgerSummary {
  const CashShiftLedgerSummary({
    required this.accountLedgers,
    required this.salesTotalCop,
    required this.expensesTotalCop,
  });

  final List<CashShiftAccountLedger> accountLedgers;
  final int salesTotalCop;
  final int expensesTotalCop;

  int get netTotalCop => salesTotalCop - expensesTotalCop;

  Map<String, int> get expectedClosingByAccountId => {
    for (final ledger in accountLedgers)
      ledger.accountId: ledger.expectedClosingCop,
  };

  int get totalExpectedClosingCop => expectedClosingByAccountId.values.fold(
    0,
    (sum, value) => sum + value,
  );
}
