import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Arma [CashShiftReportData] a partir de un turno cerrado y su ledger.
class CashShiftReportComposer {
  CashShiftReportComposer({
    required CashShiftLedgerService ledgerService,
  }) : _ledgerService = ledgerService;

  final CashShiftLedgerService _ledgerService;

  /// Construye el reporte Z para [shift] ya persistido como `closed`.
  Future<CashShiftReportData> build({
    required CashShiftModel shift,
    required Map<String, String> accountNames,
    required String businessDisplayName,
    DateTime? generatedAt,
  }) async {
    final ledger = await _ledgerService.buildShiftLedger(
      userId: shift.userId,
      shiftId: shift.id,
      openingBalances: shift.ledgerOpeningBalances(),
      accountNames: accountNames,
    );

    final salesBreakdown = await _ledgerService.buildSalesPaymentBreakdown(
      userId: shift.userId,
      shiftId: shift.id,
      accountNames: accountNames,
    );

    final mainName = accountNames[shift.mainAccountId] ?? 'Caja mayor';
    final arqueoRows = _buildArqueoRows(
      shift: shift,
      ledger: ledger,
      expectedClosing: shift.expectedClosing,
      countedClosing: shift.countedClosing,
      variances: shift.variances,
    );

    return CashShiftReportData(
      generatedAt: generatedAt ?? DateTime.now(),
      businessDisplayName: businessDisplayName,
      shiftId: shift.id,
      openedAt: shift.openedAt,
      closedAt: shift.closedAt,
      openedByName: shift.openedByName,
      closedByName: shift.closedByName ?? '',
      mainAccountName: mainName,
      mainAccountCountedCop: shift.countedClosing[shift.mainAccountId] ?? 0,
      salesTotalCop: ledger.salesTotalCop,
      salesByAccountName: salesBreakdown.byAccountName,
      salesByPaymentMethodLabel: salesBreakdown.byPaymentMethodLabel,
      operationalExpensesCop: _sumLedgerLines(ledger, '- Gasto operativo'),
      purchasesCop: _sumLedgerLines(ledger, '- Compras'),
      supplierPaymentsCop: _sumLedgerLines(ledger, '- Pago proveedor'),
      externalCreditsCop: _sumLedgerLines(ledger, '+ Ingreso de saldo'),
      debtPaymentsCop: _sumLedgerLines(ledger, '+ Abono fiado'),
      ownerWithdrawalsCop: _sumLedgerLines(ledger, '- Retiro ganancia dueño'),
      transfersInCop: _sumLedgerLines(ledger, '+ Transferencia entrante'),
      transfersOutCop: _sumLedgerLines(ledger, '- Transferencia saliente'),
      arqueoRows: arqueoRows,
      bankReconciliation: buildCashShiftReportBankReconciliation(
        shift: shift,
        accountNames: accountNames,
        expectedClosing: shift.expectedClosing,
      ),
      notes: shift.notes,
    );
  }

  /// Reporte inmediatamente tras cerrar (antes de que el stream actualice el modelo).
  CashShiftReportData buildFromCloseSnapshot({
    required CashShiftModel shiftBeforeClose,
    required CashShiftLedgerSummary ledger,
    required Map<String, int> expectedClosing,
    required Map<String, int> countedClosing,
    required Map<String, int> variances,
    required Map<String, String> accountNames,
    required String businessDisplayName,
    required String closedByName,
    required CashShiftSalesPaymentBreakdown salesBreakdown,
    String? notes,
    DateTime? closedAt,
    DateTime? generatedAt,
    int? bankClosingBalanceCop,
    int? bankVarianceCop,
  }) {
    final mainName =
        accountNames[shiftBeforeClose.mainAccountId] ?? 'Caja mayor';
    final arqueoRows = _buildArqueoRows(
      shift: shiftBeforeClose,
      ledger: ledger,
      expectedClosing: expectedClosing,
      countedClosing: countedClosing,
      variances: variances,
    );

    return CashShiftReportData(
      generatedAt: generatedAt ?? DateTime.now(),
      businessDisplayName: businessDisplayName,
      shiftId: shiftBeforeClose.id,
      openedAt: shiftBeforeClose.openedAt,
      closedAt: closedAt ?? DateTime.now(),
      openedByName: shiftBeforeClose.openedByName,
      closedByName: closedByName,
      mainAccountName: mainName,
      mainAccountCountedCop:
          countedClosing[shiftBeforeClose.mainAccountId] ?? 0,
      salesTotalCop: ledger.salesTotalCop,
      salesByAccountName: salesBreakdown.byAccountName,
      salesByPaymentMethodLabel: salesBreakdown.byPaymentMethodLabel,
      operationalExpensesCop: _sumLedgerLines(ledger, '- Gasto operativo'),
      purchasesCop: _sumLedgerLines(ledger, '- Compras'),
      supplierPaymentsCop: _sumLedgerLines(ledger, '- Pago proveedor'),
      externalCreditsCop: _sumLedgerLines(ledger, '+ Ingreso de saldo'),
      debtPaymentsCop: _sumLedgerLines(ledger, '+ Abono fiado'),
      ownerWithdrawalsCop: _sumLedgerLines(ledger, '- Retiro ganancia dueño'),
      transfersInCop: _sumLedgerLines(ledger, '+ Transferencia entrante'),
      transfersOutCop: _sumLedgerLines(ledger, '- Transferencia saliente'),
      arqueoRows: arqueoRows,
      bankReconciliation: buildCashShiftReportBankReconciliation(
        shift: shiftBeforeClose,
        accountNames: accountNames,
        expectedClosing: expectedClosing,
        bankClosingBalanceCop: bankClosingBalanceCop,
        bankVarianceCop: bankVarianceCop,
      ),
      notes: notes,
    );
  }

  List<CashShiftReportArqueoRow> _buildArqueoRows({
    required CashShiftModel shift,
    required CashShiftLedgerSummary ledger,
    required Map<String, int> expectedClosing,
    required Map<String, int> countedClosing,
    required Map<String, int> variances,
  }) {
    final arqueoRows = <CashShiftReportArqueoRow>[];
    for (final account in ledger.accountLedgers) {
      if (!cashShiftReportIncludesAccountInArqueo(
        shift: shift,
        accountId: account.accountId,
      )) {
        continue;
      }
      final expected = expectedClosing[account.accountId] ??
          account.expectedClosingCop;
      final counted = countedClosing[account.accountId] ?? 0;
      final variance =
          variances[account.accountId] ?? (counted - expected);
      arqueoRows.add(
        CashShiftReportArqueoRow(
          accountName: account.accountName,
          isMainAccount: account.accountId == shift.mainAccountId,
          expectedCop: expected,
          countedCop: counted,
          varianceCop: variance,
        ),
      );
    }
    arqueoRows.sort((a, b) {
      if (a.isMainAccount != b.isMainAccount) {
        return a.isMainAccount ? -1 : 1;
      }
      return a.accountName.compareTo(b.accountName);
    });
    return arqueoRows;
  }

  int _sumLedgerLines(CashShiftLedgerSummary ledger, String label) {
    var total = 0;
    for (final account in ledger.accountLedgers) {
      for (final line in account.lines) {
        if (line.label == label) {
          total += line.signedAmountCop.abs();
        }
      }
    }
    return total;
  }
}
