import 'package:punto_frio_donde_angel/data/models/debt/debt_model.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_status.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_model.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/week_summary/week_summary_snapshot.dart';
import 'package:punto_frio_donde_angel/data/services/week_summary/week_summary_math.dart';

/// Ensambla [WeekSummarySnapshot] a partir de datos ya leídos (sin I/O).
class WeekSummaryComposer {
  WeekSummaryComposer._();

  /// Construye el snapshot y la lista de fiados abiertos con saldo (más antiguos primero).
  ///
  /// [legacySaleDetails] debe corresponder solo a ventas en [sales] sin `total_cost_cop`
  /// (documentos legacy). Si se mezclan líneas de ventas con costo guardado,
  /// el CMV dejará de alinearse con [totalVentasCop].
  static WeekSummarySnapshot compose({
    required DateTime rangeStart,
    required DateTime rangeEndExclusive,
    required List<SaleModel> sales,
    required List<SaleDetailModel> legacySaleDetails,
    required Map<String, ProductModel> productsById,
    required List<OperationalExpenseModel> operationalExpenses,
    required List<SupplierModel> suppliers,
    required List<DebtModel> debts,
    required List<FinancialAccountModel> activeAccounts,
  }) {
    final totalVentas = totalVentasCopFromSales(sales);
    final cmv = totalCmvCopForPeriod(
      sales: sales,
      legacySaleDetails: legacySaleDetails,
      productsById: productsById,
    );
    final margenBruto = totalVentas - cmv;
    final gastos = operationalExpenses.fold<int>(
      0,
      (s, e) => s + e.amountCop,
    );
    final margenNeto = margenBruto - gastos;
    final reparto = repartoSugeridoFromMargenNeto(margenNeto);

    final suppliersDebt = suppliers.fold<int>(
      0,
      (s, e) => s + e.outstandingDebtCop,
    );

    final openDebts = debts
        .where(
          (d) =>
              d.status == DebtStatus.open && d.remainingAmountCop > 0,
        )
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final receivable = openDebts.fold<int>(
      0,
      (s, d) => s + d.remainingAmountCop,
    );

    final liquid = activeAccounts
        .where((a) => a.isActive)
        .fold<int>(0, (s, a) => s + a.currentBalance);

    final preview = <WeekSummaryDebtPreviewRow>[
      for (final d in openDebts)
        WeekSummaryDebtPreviewRow(
          debtorName: d.debtorName,
          remainingCop: d.remainingAmountCop,
          createdAt: d.createdAt,
        ),
    ];

    final base = margenNeto < 0 ? 0 : margenNeto;

    return WeekSummarySnapshot(
      rangeStart: rangeStart,
      rangeEndExclusive: rangeEndExclusive,
      totalVentasCop: totalVentas,
      totalOutstandingSuppliersCop: suppliersDebt,
      totalOpenDebtsRemainingCop: receivable,
      liquidCashCop: liquid,
      cmvCop: cmv,
      margenBrutoCop: margenBruto,
      gastosOperativosCop: gastos,
      margenNetoCop: margenNeto,
      baseRepartoCop: base,
      inversionSugeridaCop: reparto.inversionSugeridaCop,
      gananciaDuenoSugeridaCop: reparto.gananciaDuenoCop,
      debtPreviewRows: preview,
    );
  }
}
