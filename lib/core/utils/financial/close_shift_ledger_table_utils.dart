import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_ledger_summary.dart';

/// Fila de la tabla de resumen del wizard (paso 1 web).
class CloseShiftLedgerTableRow {
  const CloseShiftLedgerTableRow({
    required this.accountId,
    required this.accountName,
    required this.isMainAccount,
    required this.openingCop,
    required this.salesCop,
    required this.incomeCop,
    required this.expensesCop,
    required this.purchasesCop,
    required this.expectedCop,
  });

  final String accountId;
  final String accountName;
  final bool isMainAccount;
  final int openingCop;
  final int salesCop;
  final int incomeCop;
  final int expensesCop;
  final int purchasesCop;
  final int expectedCop;
}

/// Agrega líneas del ledger en columnas de la tabla de cierre (paso 1).
abstract final class CloseShiftLedgerTableUtils {
  static List<CloseShiftLedgerTableRow> buildRows({
    required CashShiftLedgerSummary ledger,
    required String? mainAccountId,
    Set<String> excludeAccountIds = const {},
  }) {
    final rows = ledger.accountLedgers
        .where((account) => !excludeAccountIds.contains(account.accountId))
        .map((account) {
      return CloseShiftLedgerTableRow(
        accountId: account.accountId,
        accountName: account.accountName,
        isMainAccount: account.accountId == mainAccountId,
        openingCop: _sumLines(account.lines, const {'Apertura'}),
        salesCop: _sumLines(account.lines, const {'+ Ventas'}),
        // Las transferencias (entrante +, saliente −) se netean aquí en Ingresos:
        // no son gastos, solo mueven saldo entre cuentas propias. Este neto puede
        // quedar negativo si en la cuenta salió más de lo que entró.
        incomeCop: _sumLines(
          account.lines,
          const {
            '+ Ingreso de saldo',
            '+ Transferencia entrante',
            '- Transferencia saliente',
            '+ Abono fiado',
          },
        ),
        expensesCop: _sumLines(
          account.lines,
          const {
            '- Gasto operativo',
            '- Retiro ganancia dueño',
            '- Pago proveedor',
          },
        ).abs(),
        purchasesCop: _sumLines(account.lines, const {'- Compras'}).abs(),
        expectedCop: account.expectedClosingCop,
      );
    }).toList();

    rows.sort((a, b) {
      if (a.isMainAccount != b.isMainAccount) {
        return a.isMainAccount ? -1 : 1;
      }
      return a.accountName.compareTo(b.accountName);
    });
    return rows;
  }

  static CloseShiftLedgerTableRow buildTotals(
    List<CloseShiftLedgerTableRow> rows,
  ) {
    return CloseShiftLedgerTableRow(
      accountId: '',
      accountName: 'TOTAL',
      isMainAccount: false,
      openingCop: _sumColumn(rows, (r) => r.openingCop),
      salesCop: _sumColumn(rows, (r) => r.salesCop),
      incomeCop: _sumColumn(rows, (r) => r.incomeCop),
      expensesCop: _sumColumn(rows, (r) => r.expensesCop),
      purchasesCop: _sumColumn(rows, (r) => r.purchasesCop),
      expectedCop: _sumColumn(rows, (r) => r.expectedCop),
    );
  }

  static int _sumLines(
    List<CashShiftLedgerLine> lines,
    Set<String> labels,
  ) {
    return lines
        .where((line) => labels.contains(line.label))
        .fold<int>(0, (sum, line) => sum + line.signedAmountCop);
  }

  static int _sumColumn(
    List<CloseShiftLedgerTableRow> rows,
    int Function(CloseShiftLedgerTableRow row) pick,
  ) {
    return rows.fold<int>(0, (sum, row) => sum + pick(row));
  }
}
