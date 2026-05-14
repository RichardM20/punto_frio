/// Fila corta «me deben» (fiados abiertos más antiguos primero).
class WeekSummaryDebtPreviewRow {
  const WeekSummaryDebtPreviewRow({
    required this.debtorName,
    required this.remainingCop,
    required this.createdAt,
  });

  final String debtorName;
  final int remainingCop;
  final DateTime createdAt;
}

/// Totales del resumen «Semana a semana» para un rango **[start, end)**.
///
/// Stock: [totalVentasCop] y CMV/márgenes alineados a ventas con [SaleModel.totalFinal];
/// deuda a proveedores es **snapshot** actual (no depende del periodo).
class WeekSummarySnapshot {
  const WeekSummarySnapshot({
    required this.rangeStart,
    required this.rangeEndExclusive,
    required this.totalVentasCop,
    required this.totalOutstandingSuppliersCop,
    required this.totalOpenDebtsRemainingCop,
    required this.liquidCashCop,
    required this.cmvCop,
    required this.margenBrutoCop,
    required this.gastosOperativosCop,
    required this.margenNetoCop,
    required this.baseRepartoCop,
    required this.inversionSugeridaCop,
    required this.gananciaDuenoSugeridaCop,
    required this.debtPreviewRows,
  });

  final DateTime rangeStart;
  final DateTime rangeEndExclusive;

  final int totalVentasCop;
  final int totalOutstandingSuppliersCop;

  /// Suma de saldos pendientes de fiados **abiertos** con `remainingAmountCop` > 0.
  final int totalOpenDebtsRemainingCop;
  final int liquidCashCop;

  final int cmvCop;
  final int margenBrutoCop;
  final int gastosOperativosCop;
  final int margenNetoCop;

  final int baseRepartoCop;
  final int inversionSugeridaCop;
  final int gananciaDuenoSugeridaCop;

  /// Fiados abiertos con saldo pendiente; mismo criterio que [totalOpenDebtsRemainingCop],
  /// ordenados por fecha de creación ascendente (más antiguos primero).
  final List<WeekSummaryDebtPreviewRow> debtPreviewRows;
}
