import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_model.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_status.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_category.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_model.dart';
import 'package:punto_frio_donde_angel/data/services/week_summary/week_summary_composer.dart';
import 'package:punto_frio_donde_angel/data/services/week_summary/week_summary_math.dart';

void main() {
  group('week_summary_math', () {
    test('ratioPercentOverSales: null si ventas <= 0', () {
      expect(ratioPercentOverSales(0, 100), isNull);
      expect(ratioPercentOverSales(-1, 100), isNull);
    });

    test('ratioPercentOverSales: truncación hacia cero', () {
      expect(ratioPercentOverSales(3, 1), 33);
      expect(ratioPercentOverSales(100, 33), 33);
    });

    test('ratioPercentOfRepartoBase: null si base <= 0', () {
      expect(ratioPercentOfRepartoBase(0, 40), isNull);
      expect(ratioPercentOfRepartoBase(-1, 40), isNull);
    });

    test('repartoSugeridoFromMargenNeto: negativo → base 0 y ceros', () {
      final r = repartoSugeridoFromMargenNeto(-500);
      expect(r.gananciaDuenoCop, 0);
      expect(r.inversionSugeridaCop, 0);
    });

    test('repartoSugeridoFromMargenNeto: 25 % dueño (entero) + resto inversión', () {
      final r = repartoSugeridoFromMargenNeto(100);
      expect(r.gananciaDuenoCop, 25);
      expect(r.inversionSugeridaCop, 75);
    });

    test('repartoSugeridoFromMargenNeto: residuo va a inversión (regla roadmap)', () {
      final r = repartoSugeridoFromMargenNeto(101);
      expect(r.gananciaDuenoCop, 25);
      expect(r.inversionSugeridaCop, 76);
      expect(r.gananciaDuenoCop + r.inversionSugeridaCop, 101);
    });

    test('repartoSugeridoFromMargenNeto: base pequeña', () {
      final r = repartoSugeridoFromMargenNeto(1);
      expect(r.gananciaDuenoCop, 0);
      expect(r.inversionSugeridaCop, 1);
    });

    test('totalVentasCopFromSales suma totalFinal', () {
      expect(
        totalVentasCopFromSales([
          _sale(id: 'a', totalFinal: 1000),
          _sale(id: 'b', totalFinal: 2500),
        ]),
        3500,
      );
    });

    test('computeCmvCopFromSaleDetails: costo por unidad desde caja', () {
      final p = ProductModel(
        id: 'p1',
        name: 'P',
        stockUnits: 0,
        minimumThreshold: 0,
        unitsPerBox: 24,
        costPerBoxCOP: 24_000,
        prices: const {'unidad_fria': 2000},
      );
      final details = [
        _detail(productId: 'p1', unitsDeducted: 10),
      ];
      expect(computeCmvCopFromSaleDetails(details, {'p1': p}), 10_000);
    });

    test('computeCmvCopFromSaleDetails: producto ausente no suma', () {
      final details = [
        _detail(productId: 'missing', unitsDeducted: 99),
      ];
      expect(computeCmvCopFromSaleDetails(details, {}), 0);
    });

    test('totalCmvCopForPeriod: usa costo guardado y legacy híbrido', () {
      final product = ProductModel(
        id: 'p1',
        name: 'P',
        stockUnits: 0,
        minimumThreshold: 0,
        unitsPerBox: 24,
        costPerBoxCOP: 24_000,
        prices: const {'unidad_fria': 2000},
      );
      final sales = [
        _sale(id: 'stored', totalFinal: 10_000, totalCostCop: 1234),
        _sale(id: 'legacy', totalFinal: 5000),
      ];
      final legacyDetails = [
        _detail(productId: 'p1', unitsDeducted: 2),
      ];
      expect(
        totalCmvCopForPeriod(
          sales: sales,
          legacySaleDetails: legacyDetails,
          productsById: {'p1': product},
        ),
        1234 + 2000,
      );
    });
  });

  group('week_summary_composer', () {
    final rangeStart = DateTime(2026, 5, 1);
    final rangeEnd = DateTime(2026, 5, 8);

    test('pipeline feliz: ventas con costo guardado no usan catálogo', () {
      final sales = [
        _sale(id: 's1', totalFinal: 20_000, totalCostCop: 4500),
      ];
      final product = ProductModel(
        id: 'p1',
        name: 'P',
        stockUnits: 0,
        minimumThreshold: 0,
        unitsPerBox: 24,
        costPerBoxCOP: 24_000,
        prices: const {'unidad_fria': 2000},
      );

      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: sales,
        legacySaleDetails: const [],
        productsById: {'p1': product},
        operationalExpenses: const [],
        suppliers: const [],
        debts: const [],
        activeAccounts: const [],
      );

      expect(snap.cmvCop, 4500);
      expect(snap.margenBrutoCop, 15_500);
    });

    test('pipeline feliz: ventas, CMV, márgenes y reparto coherentes', () {
      final sales = [_sale(id: 's1', totalFinal: 20_000)];
      final details = [
        _detail(productId: 'p1', unitsDeducted: 5),
      ];
      final product = ProductModel(
        id: 'p1',
        name: 'P',
        stockUnits: 0,
        minimumThreshold: 0,
        unitsPerBox: 24,
        costPerBoxCOP: 24_000,
        prices: const {'unidad_fria': 2000},
      );
      final expenses = [
        _expense(amountCop: 3000),
      ];

      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: sales,
        legacySaleDetails: details,
        productsById: {'p1': product},
        operationalExpenses: expenses,
        suppliers: [
          _supplier(outstanding: 10_000),
        ],
        debts: const [],
        activeAccounts: [
          _account(balance: 50_000),
        ],
      );

      expect(snap.totalVentasCop, 20_000);
      expect(snap.cmvCop, 5_000);
      expect(snap.margenBrutoCop, 15_000);
      expect(snap.gastosOperativosCop, 3000);
      expect(snap.margenNetoCop, 12_000);
      expect(snap.baseRepartoCop, 12_000);
      expect(snap.gananciaDuenoSugeridaCop, 3000);
      expect(snap.inversionSugeridaCop, 9000);
      expect(
        snap.gananciaDuenoSugeridaCop + snap.inversionSugeridaCop,
        snap.baseRepartoCop,
      );
      expect(snap.totalOutstandingSuppliersCop, 10_000);
      expect(snap.liquidCashCop, 50_000);
    });

    test('margen neto negativo: base reparto 0 y snapshot conserva neto negativo', () {
      final sales = [_sale(id: 's1', totalFinal: 5000)];
      final details = [
        _detail(productId: 'p1', unitsDeducted: 10),
      ];
      final product = ProductModel(
        id: 'p1',
        name: 'P',
        stockUnits: 0,
        minimumThreshold: 0,
        unitsPerBox: 24,
        costPerBoxCOP: 24_000,
        prices: const {'unidad_fria': 2000},
      );

      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: sales,
        legacySaleDetails: details,
        productsById: {'p1': product},
        operationalExpenses: [
          _expense(amountCop: 10_000),
        ],
        suppliers: const [],
        debts: const [],
        activeAccounts: const [],
      );

      expect(snap.cmvCop, 10_000);
      expect(snap.margenBrutoCop, -5000);
      expect(snap.margenNetoCop, -15_000);
      expect(snap.baseRepartoCop, 0);
      expect(snap.gananciaDuenoSugeridaCop, 0);
      expect(snap.inversionSugeridaCop, 0);
    });

    test('ventas 0: porcentajes N/A pero reparto sobre base 0', () {
      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: const [],
        legacySaleDetails: const [],
        productsById: {},
        operationalExpenses: const [],
        suppliers: const [],
        debts: const [],
        activeAccounts: const [],
      );
      expect(snap.totalVentasCop, 0);
      expect(ratioPercentOverSales(snap.totalVentasCop, snap.cmvCop), isNull);
      expect(snap.baseRepartoCop, 0);
      expect(snap.gananciaDuenoSugeridaCop, 0);
      expect(snap.inversionSugeridaCop, 0);
    });

    test('fiados abiertos: orden más antiguo primero y lista completa', () {
      final t0 = DateTime(2026, 1, 1);
      final t1 = DateTime(2026, 2, 1);
      final debts = <DebtModel>[
        for (var i = 0; i < 7; i++)
          _debt(
            id: 'd$i',
            createdAt: t1.add(Duration(days: i)),
            remaining: 100 * (i + 1),
          ),
        _debt(
          id: 'old',
          createdAt: t0,
          remaining: 999,
        ),
      ];

      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: const [],
        legacySaleDetails: const [],
        productsById: {},
        operationalExpenses: const [],
        suppliers: const [],
        debts: debts,
        activeAccounts: const [],
      );

      expect(snap.debtPreviewRows.length, 8);
      expect(snap.debtPreviewRows.first.debtorName, 'old');
      expect(snap.debtPreviewRows.first.remainingCop, 999);
      final sumRows = snap.debtPreviewRows.fold<int>(
        0,
        (s, r) => s + r.remainingCop,
      );
      expect(sumRows, snap.totalOpenDebtsRemainingCop);
      expect(snap.totalOpenDebtsRemainingCop, greaterThan(0));
    });

    test('solo fiados pagados no suman ni aparecen en preview', () {
      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: const [],
        legacySaleDetails: const [],
        productsById: {},
        operationalExpenses: const [],
        suppliers: const [],
        debts: [
          DebtModel(
            id: 'x',
            userId: 'u',
            debtorId: 'd',
            debtorName: 'Nadie',
            status: DebtStatus.paid,
            totalAmountCop: 1000,
            paidAmountCop: 1000,
            remainingAmountCop: 0,
            createdAt: DateTime(2026, 3, 1),
            closedAt: DateTime(2026, 3, 2),
            saleId: null,
            lineDocumentIds: const [],
            paymentDocumentIds: const [],
            linesCount: 0,
          ),
        ],
        activeAccounts: const [],
      );
      expect(snap.totalOpenDebtsRemainingCop, 0);
      expect(snap.debtPreviewRows, isEmpty);
    });

    test('cuentas inactivas no suman en liquidez', () {
      final snap = WeekSummaryComposer.compose(
        rangeStart: rangeStart,
        rangeEndExclusive: rangeEnd,
        sales: const [],
        legacySaleDetails: const [],
        productsById: {},
        operationalExpenses: const [],
        suppliers: const [],
        debts: const [],
        activeAccounts: [
          FinancialAccountModel(
            id: 'a',
            name: 'Caja',
            accountType: AccountType.cash,
            currentBalance: 10_000,
            isActive: true,
          ),
          FinancialAccountModel(
            id: 'b',
            name: 'Banco',
            accountType: AccountType.bank,
            currentBalance: 99_000,
            isActive: false,
          ),
        ],
      );
      expect(snap.liquidCashCop, 10_000);
    });
  });
}

SaleModel _sale({
  required String id,
  required int totalFinal,
  int? totalCostCop,
}) {
  return SaleModel(
    id: id,
    date: DateTime(2026, 5, 2),
    description: '',
    itemsCount: 1,
    subtotalBeforeDiscount: totalFinal,
    discountAmount: 0,
    totalFinal: totalFinal,
    total: totalFinal,
    paymentMode: 'single',
    totalCostCop: totalCostCop,
  );
}

SaleDetailModel _detail({
  required String productId,
  required int unitsDeducted,
}) {
  return SaleDetailModel(
    id: 'line',
    productId: productId,
    productName: 'P',
    quantity: 1,
    subtotal: 0,
    temperature: 'fria',
    unitType: 'unidad',
    unitsDeducted: unitsDeducted,
  );
}

OperationalExpenseModel _expense({required int amountCop}) {
  return OperationalExpenseModel(
    id: 'e1',
    userId: 'u',
    description: 'Gasto',
    amountCop: amountCop,
    category: OperationalExpenseCategory.other,
    otherCategoryNote: '',
    expenseDate: DateTime(2026, 5, 2),
    financialAccountId: 'acc',
    financialAccountName: 'Caja',
    createdAt: DateTime(2026, 5, 2),
    status: 'active',
  );
}

SupplierModel _supplier({required int outstanding}) {
  return SupplierModel(
    id: 'sup',
    userId: 'u',
    name: 'Prov',
    phone: '',
    email: '',
    outstandingDebtCop: outstanding,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

FinancialAccountModel _account({required int balance}) {
  return FinancialAccountModel(
    id: 'acc',
    name: 'Caja',
    accountType: AccountType.cash,
    currentBalance: balance,
    isActive: true,
  );
}

DebtModel _debt({
  required String id,
  required DateTime createdAt,
  required int remaining,
}) {
  return DebtModel(
    id: id,
    userId: 'u',
    debtorId: 'debtor_$id',
    debtorName: id,
    status: DebtStatus.open,
    totalAmountCop: remaining,
    paidAmountCop: 0,
    remainingAmountCop: remaining,
    createdAt: createdAt,
    closedAt: null,
    saleId: null,
    lineDocumentIds: const [],
    paymentDocumentIds: const [],
    linesCount: 0,
  );
}
