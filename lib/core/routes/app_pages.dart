import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

abstract class Routes {
  static const INITIAL = '/';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const HOME = '/home';
  static const INVENTORYPAGE = '/inventory_page';

  /// Alta producto configurable (Fase 1).
  static const CONFIGURE_PRODUCT = '/configure_product';

  /// Edición; parámetro [productId].
  static const CONFIGURE_PRODUCT_EDIT = '/configure_product/:productId';

  static String configureProductEditPath(String productId) =>
      '/configure_product/$productId';
  static const BALANCE_TRANSFER = '/balance_transfer';
  static const BALANCE_TRANSFER_HISTORY = '/balance_transfer_history';
  static const ACCOUNT_BALANCE_CREDIT = '/account_balance_credit';
  static const ACCOUNT_BALANCE_CREDIT_HISTORY =
      '/account_balance_credit_history';

  /// Alta de fiado (deudor + líneas).
  static const DEBT_CREATE = '/debt_create';

  /// Detalle de deuda; parámetro de ruta [debtId].
  static const DEBT_DETAIL = '/debt_detail/:debtId';

  /// Lista todos los fiados (`debts`) de un deudor; parámetro [debtorId].
  static const DEBTOR_DEBTS = '/debtor_debts/:debtorId';
  static const DEBTS = '/debts';
  static const SUPPLIERS = '/suppliers';
  static const SUPPLIER_CREATE = '/supplier_create';
  static const SUPPLIER_DETAIL = '/supplier_detail/:supplierId';

  /// Gastos operativos (listado).
  static const OPERATIONAL_EXPENSES = '/operational_expenses';

  /// Resumen operativo «Semana a semana».
  static const WEEK_SUMMARY = '/week_summary';

  /// Arqueo de inventario por periodo.
  static const INVENTORY_PERIOD = '/inventory_period';

  /// Captura del conteo físico del arqueo (un solo paso).
  static const INVENTORY_PERIOD_COUNT = '/inventory_period/count';

  /// Extractos trimestrales (ventas / compras).
  static const QUARTER_EXTRACTS = '/quarter_extracts';

  /// Detalle de una venta del historial; recibe [SaleModel] como argumento.
  static const SALE_DETAIL = '/sale_detail';

  /// Detalle de una compra del historial; recibe [PurchaseModel] como argumento.
  static const PURCHASE_DETAIL = '/purchase_detail';

  /// Historial retiros / reinversiones ganancia dueño.
  static const OWNER_PROFIT_DISPOSITION_HISTORY =
      '/owner_profit_disposition_history';

  /// Historial local de novedades de versión.
  static const RELEASE_NOTES_HISTORY = '/release_notes_history';

  /// Ayuda in-app (FAQ por función).
  static const HELP = '/help';

  /// Configuración del negocio (nombre en AppBar de Inventario).
  static const BUSINESS_SETTINGS = '/business_settings';

  /// Cierre de caja (turnos y arqueo).
  static const CASH_SHIFT = '/cash_shift';

  /// Alta de cuenta ayudante (solo dueño).
  static const CREATE_ASSISTANT = '/create_assistant';

  /// Asignación de caja menor a ayudantes (solo dueño).
  static const ASSISTANTS_MANAGEMENT = '/assistants_management';

  /// Cobra diarios (préstamos con interés).
  static const DAILY_LENDING = '/daily_lending';
  static const BORROWER_LOANS = '/borrower_loans/:borrowerId';
  static const DAILY_LOAN_CREATE = '/daily_loan_create/:borrowerId';
  static const DAILY_LOAN_DETAIL = '/daily_loan/:loanId';

  static String borrowerLoansPath(String borrowerId) =>
      '/borrower_loans/$borrowerId';
  static String createDailyLoanPath(String borrowerId) =>
      '/daily_loan_create/$borrowerId';
  static String dailyLoanDetailPath(String loanId) => '/daily_loan/$loanId';

  /// Ruta concreta para navegar al detalle de la deuda [debtId].
  static String debtDetailPath(String debtId) => '/debt_detail/$debtId';

  static String debtorDebtsPath(String debtorId) => '/debtor_debts/$debtorId';
  static String supplierDetailPath(String supplierId) =>
      '/supplier_detail/$supplierId';
}

abstract class AppPages {
  static final pages = [
    GetPage(
      name: Routes.INITIAL,
      page: () => const SizedBox.shrink(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => LoginPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(name: Routes.REGISTER, page: () => RegisterPage()),
    GetPage(
      name: Routes.HOME,
      page: () => HomePage(),
      binding: InventoryBinding(),
    ),

    GetPage(name: Routes.INVENTORYPAGE, page: () => InventoryPage()),
    GetPage(
      name: Routes.CONFIGURE_PRODUCT,
      page: () => const CreateProductPage(),
      binding: CreateProductBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.CONFIGURE_PRODUCT_EDIT,
      page: () => const CreateProductPage(),
      binding: CreateProductBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.BALANCE_TRANSFER,
      page: () => const BalanceTransferPage(),
      binding: BalanceTransferBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.BALANCE_TRANSFER_HISTORY,
      page: () => const BalanceTransferHistoryPage(),
      binding: BalanceTransferHistoryBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.ACCOUNT_BALANCE_CREDIT,
      page: () => const AccountBalanceCreditPage(),
      binding: AccountBalanceCreditBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.ACCOUNT_BALANCE_CREDIT_HISTORY,
      page: () => const AccountBalanceCreditHistoryPage(),
      binding: AccountBalanceCreditHistoryBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.CASH_SHIFT,
      page: () => const CashShiftPage(),
      binding: CashShiftBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.CREATE_ASSISTANT,
      page: () => const CreateAssistantPage(),
      binding: CreateAssistantBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.ASSISTANTS_MANAGEMENT,
      page: () => const AssistantsManagementPage(),
      binding: AssistantsManagementBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.DEBTS,
      page: () => const DebtsPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.DAILY_LENDING,
      page: () => const DailyLendingPage(),
      binding: DailyLendingBinding(),
      middlewares: [AuthMiddleware(), dailyLendingMiddleware],
    ),
    GetPage(
      name: Routes.BORROWER_LOANS,
      page: () => const BorrowerLoansPage(),
      binding: BorrowerLoansBinding(),
      middlewares: [AuthMiddleware(), dailyLendingMiddleware],
    ),
    GetPage(
      name: Routes.DAILY_LOAN_CREATE,
      page: () => const CreateLoanPage(),
      binding: CreateLoanBinding(),
      middlewares: [AuthMiddleware(), dailyLendingMiddleware],
    ),
    GetPage(
      name: Routes.DAILY_LOAN_DETAIL,
      page: () => const LoanDetailPage(),
      binding: LoanDetailBinding(),
      middlewares: [AuthMiddleware(), dailyLendingMiddleware],
    ),
    GetPage(
      name: Routes.DEBT_CREATE,
      page: () => const CreateDebtPage(),
      binding: CreateDebtBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.DEBT_DETAIL,
      page: () => const DebtDetailPage(),
      binding: DebtDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.DEBTOR_DEBTS,
      page: () => const DebtorDebtsPage(),
      binding: DebtorDebtsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.SUPPLIERS,
      page: () => const SuppliersPage(),
      bindings: [SuppliersBinding(), CreateSupplierBinding()],
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),

    GetPage(
      name: Routes.SUPPLIER_CREATE,
      page: () => const CreateSupplierPage(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.SUPPLIER_DETAIL,
      page: () => const SupplierDetailPage(),
      binding: SupplierDetailBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.OPERATIONAL_EXPENSES,
      page: () => const OperationalExpensesPage(),
      bindings: [
        OperationalExpensesBinding(),
        RegisterOperationalExpenseBinding(),
      ],
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.SALE_DETAIL,
      page: () => const SaleDetailPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.PURCHASE_DETAIL,
      page: () => const PurchaseDetailPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.WEEK_SUMMARY,
      page: () => const WeekSummaryPage(),
      binding: WeekSummaryBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.INVENTORY_PERIOD,
      page: () => const InventoryPeriodPage(),
      binding: InventoryPeriodBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.INVENTORY_PERIOD_COUNT,
      page: () => const InventoryPeriodProductCountPage(),
      binding: InventoryPeriodBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.QUARTER_EXTRACTS,
      page: () => const QuarterExtractsPage(),
      binding: QuarterExtractsBinding(),
      middlewares: [AuthMiddleware(), quarterExtractsMiddleware],
    ),
    GetPage(
      name: Routes.OWNER_PROFIT_DISPOSITION_HISTORY,
      page: () => const OwnerProfitDispositionHistoryPage(),
      binding: OwnerProfitDispositionHistoryBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
    GetPage(
      name: Routes.RELEASE_NOTES_HISTORY,
      page: () => const ReleaseNotesHistoryPage(),
      binding: ReleaseNotesHistoryBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.HELP,
      page: () => const HelpPage(),
      binding: HelpBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: Routes.BUSINESS_SETTINGS,
      page: () => const BusinessSettingsPage(),
      binding: BusinessSettingsBinding(),
      middlewares: [AuthMiddleware(), ownerOnlyMiddleware],
    ),
  ];
}
