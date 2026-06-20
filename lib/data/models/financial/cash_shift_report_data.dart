/// Fila de arqueo en el Reporte Z (esperado vs contado).
class CashShiftReportArqueoRow {
  const CashShiftReportArqueoRow({
    required this.accountName,
    required this.isMainAccount,
    required this.expectedCop,
    required this.countedCop,
    required this.varianceCop,
  });

  final String accountName;
  final bool isMainAccount;
  final int expectedCop;
  final int countedCop;
  final int varianceCop;

  bool get isSquared => varianceCop == 0;
}

/// Conciliación bancaria del turno (apertura, esperado, cierre app, diferencia).
class CashShiftReportBankReconciliation {
  const CashShiftReportBankReconciliation({
    required this.accountName,
    required this.openingBalanceCop,
    required this.expectedClosingCop,
    required this.closingBalanceCop,
    required this.varianceCop,
  });

  final String accountName;
  final int openingBalanceCop;
  final int expectedClosingCop;
  final int closingBalanceCop;
  final int varianceCop;

  bool get isSquared => varianceCop == 0;

  /// Neto del día en la cuenta banco según ledger (esperado − apertura).
  int get netMovementCop => expectedClosingCop - openingBalanceCop;
}

/// Datos agregados para preview y PDF del Reporte Z de un turno cerrado.
class CashShiftReportData {
  const CashShiftReportData({
    required this.generatedAt,
    required this.businessDisplayName,
    required this.shiftId,
    required this.openedAt,
    required this.closedAt,
    required this.openedByName,
    required this.closedByName,
    required this.mainAccountName,
    required this.mainAccountCountedCop,
    required this.salesTotalCop,
    required this.salesByAccountName,
    required this.salesByPaymentMethodLabel,
    required this.operationalExpensesCop,
    required this.purchasesCop,
    required this.supplierPaymentsCop,
    required this.externalCreditsCop,
    required this.debtPaymentsCop,
    required this.ownerWithdrawalsCop,
    required this.transfersInCop,
    required this.transfersOutCop,
    required this.arqueoRows,
    this.bankReconciliation,
    this.notes,
    this.cancelledSalesCount = 0,
  });

  final DateTime generatedAt;
  final String businessDisplayName;
  final String shiftId;
  final DateTime? openedAt;
  final DateTime? closedAt;
  final String openedByName;
  final String closedByName;
  final String mainAccountName;
  final int mainAccountCountedCop;
  final int salesTotalCop;

  /// Monto de ventas acreditado por cuenta (nombre → COP).
  final Map<String, int> salesByAccountName;

  /// Monto de ventas por etiqueta de método (Efectivo, Banco, etc.).
  final Map<String, int> salesByPaymentMethodLabel;

  final int operationalExpensesCop;
  final int purchasesCop;
  final int supplierPaymentsCop;
  final int externalCreditsCop;
  final int debtPaymentsCop;
  final int ownerWithdrawalsCop;
  final int transfersInCop;
  final int transfersOutCop;
  final List<CashShiftReportArqueoRow> arqueoRows;

  /// Conciliación bancaria (modelo caja mayor/menor); null si el turno no tuvo banco.
  final CashShiftReportBankReconciliation? bankReconciliation;
  final String? notes;

  /// Anulaciones de venta (backlog POS); 0 hasta implementar `cancelSale`.
  final int cancelledSalesCount;

  int get totalVarianceCop =>
      arqueoRows.fold<int>(0, (sum, row) => sum + row.varianceCop);
}

/// Desglose de cobros de ventas por cuenta y método de pago.
class CashShiftSalesPaymentBreakdown {
  const CashShiftSalesPaymentBreakdown({
    required this.byAccountName,
    required this.byPaymentMethodLabel,
  });

  final Map<String, int> byAccountName;
  final Map<String, int> byPaymentMethodLabel;
}
