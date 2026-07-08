import 'package:punto_frio_donde_angel/data/models/debt/debt_model.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_model.dart';
import 'package:punto_frio_donde_angel/data/models/week_summary/week_summary_snapshot.dart';
import 'package:punto_frio_donde_angel/data/repositories/debt/debt_repository.dart';
import 'package:punto_frio_donde_angel/data/repositories/financial/financial_repository.dart';
import 'package:punto_frio_donde_angel/data/repositories/inventory/producto_repository.dart';
import 'package:punto_frio_donde_angel/data/repositories/operational_expenses/operational_expense_repository.dart';
import 'package:punto_frio_donde_angel/data/repositories/sales/sales_repository.dart';
import 'package:punto_frio_donde_angel/data/services/week_summary/week_summary_composer.dart';

/// Orquesta lecturas para el resumen «Semana a semana» (ventas, CMV, gastos, fiados, cuentas).
///
/// No expone Firestore a la UI: compone [WeekSummarySnapshot] vía [WeekSummaryComposer].
/// CMV usa `total_cost_cop` de cada venta cuando existe; ventas legacy sin el campo
/// recalculan con costo vigente del catálogo.
class WeekSummaryRepository {
  WeekSummaryRepository({
    required SalesRepository salesRepository,
    required OperationalExpenseRepository operationalExpenseRepository,
    required ProductRepository productRepository,
    required FinancialRepository financialRepository,
    required DebtRepository debtRepository,
  }) : _salesRepository = salesRepository,
       _operationalExpenseRepository = operationalExpenseRepository,
       _productRepository = productRepository,
       _financialRepository = financialRepository,
       _debtRepository = debtRepository;

  final SalesRepository _salesRepository;
  final OperationalExpenseRepository _operationalExpenseRepository;
  final ProductRepository _productRepository;
  final FinancialRepository _financialRepository;
  final DebtRepository _debtRepository;

  /// Carga y compone el snapshot para **[startInclusive, endExclusive)**.
  Future<WeekSummarySnapshot> loadSnapshot({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final salesFuture = _salesRepository.getSales(
      startInclusive: startInclusive,
      endExclusive: endExclusive,
    );
    final expensesFuture = _operationalExpenseRepository.getOperationalExpenses(
      startInclusive: startInclusive,
      endExclusive: endExclusive,
    );
    final productsFuture = _productRepository.fetchProductsOnce();
    final suppliersFuture = _operationalExpenseRepository.watchSuppliers().first;
    final debtsFuture = _debtRepository.watchDebts().first;
    final accountsFuture = _financialRepository.watchActiveAccounts().first;

    final results = await Future.wait([
      salesFuture,
      expensesFuture,
      productsFuture,
      suppliersFuture,
      debtsFuture,
      accountsFuture,
    ]);

    final sales = results[0] as List<SaleModel>;
    final expenses = results[1] as List<OperationalExpenseModel>;
    final products = results[2] as List<ProductModel>;
    final suppliers = results[3] as List<SupplierModel>;
    final debts = results[4] as List<DebtModel>;
    final accounts = results[5] as List<FinancialAccountModel>;

    final productsById = {for (final p in products) p.id: p};

    final legacySales =
        sales.where((sale) => sale.totalCostCop == null).toList();
    final legacyDetailLists = legacySales.isEmpty
        ? const <List<SaleDetailModel>>[]
        : await Future.wait(
            legacySales.map((s) => _salesRepository.getSaleDetails(s.id)),
          );
    final legacySaleDetails = legacyDetailLists.expand((e) => e).toList();

    return WeekSummaryComposer.compose(
      rangeStart: startInclusive,
      rangeEndExclusive: endExclusive,
      sales: sales,
      legacySaleDetails: legacySaleDetails,
      productsById: productsById,
      operationalExpenses: expenses,
      suppliers: suppliers,
      debts: debts,
      activeAccounts: accounts,
    );
  }
}
