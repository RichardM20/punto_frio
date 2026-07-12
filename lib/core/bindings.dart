import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/services/services.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import '../modules/modules.dart';

class MainBindings extends Bindings {
  @override
  void dependencies() {
    // Proveemos servicios de acceso a datos, repositorios y controlador raíz.
    Get.lazyPut(
      () => UserFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => UserProfileRepository(userFirestoreService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => AuthRepository(
        authService: Get.find(),
        userProfileRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );

    Get.lazyPut(() => StockMovementService(), fenix: true);
    Get.lazyPut(() => FirebaseService(), fenix: true);
    Get.lazyPut(
      () => ProductFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => SalesFirestoreService(
        firebaseService: Get.find(),
        stockMovementService: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => PurchaseFirestoreService(
        firebaseService: Get.find(),
        stockMovementService: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => FinancialFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => CashShiftLedgerService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => CashShiftFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => DebtFirestoreService(
        firebaseService: Get.find(),
        stockMovementService: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => DailyLendingFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => OperationalExpenseFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => InventoryPeriodFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );

    Get.put(
      AuthController(
        authRepository: Get.find(),
        userSessionStorageService: UserSessionStorageService.instance,
      ),
      permanent: true,
    );
  }
}

class InventoryBinding extends Bindings {
  /// Elimina dependencias ligadas al usuario autenticado actual para evitar
  /// reusar estado o factories (fenix) al iniciar sesión con otra cuenta.
  static void clearUserSessionDependencies() {
    _deleteIfPreparedOrRegistered<InventoryController>();
    _deleteIfPreparedOrRegistered<SalesController>();
    _deleteIfPreparedOrRegistered<HistoryController>();
    _deleteIfPreparedOrRegistered<PurchaseController>();
    _deleteIfPreparedOrRegistered<PurchaseHistoryController>();
    _deleteIfPreparedOrRegistered<FinancialAccountsController>();
    _deleteIfPreparedOrRegistered<BalanceTransferController>();
    _deleteIfPreparedOrRegistered<BalanceTransferHistoryController>();
    _deleteIfPreparedOrRegistered<AccountBalanceCreditController>();
    _deleteIfPreparedOrRegistered<AccountBalanceCreditHistoryController>();
    _deleteIfPreparedOrRegistered<CashShiftController>();
    _deleteIfPreparedOrRegistered<CashCloseReminderController>();
    _deleteIfPreparedOrRegistered<HomeController>();

    _deleteIfPreparedOrRegistered<ProductRepository>();
    _deleteIfPreparedOrRegistered<SalesRepository>();
    _deleteIfPreparedOrRegistered<SalesShortcutRepository>();
    _deleteIfPreparedOrRegistered<PurchaseRepository>();
    _deleteIfPreparedOrRegistered<FinancialRepository>();
    _deleteIfPreparedOrRegistered<DebtRepository>();
    _deleteIfPreparedOrRegistered<OperationalExpenseRepository>();
    _deleteIfPreparedOrRegistered<CashShiftRepository>();
    _deleteIfPreparedOrRegistered<DebtsController>();
    _deleteIfPreparedOrRegistered<CreateDebtController>();
    _deleteIfPreparedOrRegistered<DebtDetailController>();
    _deleteIfPreparedOrRegistered<SuppliersController>();
    _deleteIfPreparedOrRegistered<CreateSupplierController>();
    _deleteIfPreparedOrRegistered<SupplierDetailController>();
    _deleteIfPreparedOrRegistered<OperationalExpensesListController>();
    _deleteIfPreparedOrRegistered<RegisterOperationalExpenseController>();
    _deleteIfPreparedOrRegistered<ProductConfigureController>();
  }

  static void _deleteIfPreparedOrRegistered<T>() {
    if (Get.isRegistered<T>() || Get.isPrepared<T>()) {
      Get.delete<T>(force: true);
    }
  }

  @override
  void dependencies() {
    // Garantiza que cada login construya repos/controladores con el usuario
    // actual y no con factories residuales de una sesión anterior.
    clearUserSessionDependencies();

    Get.lazyPut(
      () => ProductRepository(
        productService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => SalesRepository(
        salesService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => SalesShortcutFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => SalesShortcutRepository(
        salesRepository: Get.find(),
        shortcutFirestoreService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => PurchaseRepository(
        purchaseService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => FinancialRepository(
        service: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => DebtRepository(
        debtFirestoreService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => OperationalExpenseRepository(
        service: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => CashShiftRepository(
        service: Get.find(),
        ledgerService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(() => HomeController(), fenix: true);

    Get.put(
      FinancialAccountsController(repository: Get.find()),
      permanent: true,
    );
    Get.put(
      CashShiftController(
        repository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      permanent: true,
    );
    Get.put(
      CashCloseReminderController(
        userProfileRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      permanent: true,
    );

    // Proveemos el servicio, repositorio y controlador
    Get.put(InventoryController(repository: Get.find()));
    Get.lazyPut(
      () => SalesController(
        repository: Get.find(),
        shortcutRepository: Get.find(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => HistoryController(
        repository: Get.find(),
        userProfileRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
    Get.lazyPut(() => PurchaseController(repository: Get.find()), fenix: true);
    Get.lazyPut(
      () => PurchaseHistoryController(repository: Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => DebtsController(repository: Get.find()), fenix: true);
    Get.lazyPut(() => SuppliersController(repository: Get.find()), fenix: true);
  }
}

/// Dependencias para [DebtorDebtsPage] (fiados de un deudor; puede abrirse sin pasar por [DebtsPage]).
class DebtorDebtsBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDebtDependencies();
    if (!Get.isRegistered<DebtsController>()) {
      Get.lazyPut(() => DebtsController(repository: Get.find()), fenix: true);
    }
  }
}

/// Dependencias para [CreateDebtPage] (puede abrirse sin pasar por el home).
class CreateDebtBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDebtDependencies();
    Get.lazyPut(
      () => CreateDebtController(
        debtRepository: Get.find(),
        preselectedDebtorId: Get.parameters['debtorId'],
      ),
    );
  }
}

/// Dependencias para [DebtDetailPage].
class DebtDetailBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDebtDependencies();
    Get.lazyPut(
      () => DebtDetailController(
        debtId: Get.parameters['debtId'] ?? '',
        repository: Get.find(),
      ),
    );
  }
}

void _ensureDebtDependencies() {
  _ensureFinancialDependenciesForBalanceTransfer();
  if (!Get.isRegistered<DebtRepository>()) {
    Get.lazyPut(
      () => DebtRepository(
        debtFirestoreService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
  }
}

void _ensureDailyLendingDependencies() {
  _ensureFinancialDependenciesForBalanceTransfer();
  if (!Get.isRegistered<DailyLendingRepository>()) {
    Get.lazyPut(
      () => DailyLendingRepository(
        service: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
  }
}

/// Dependencias para [DailyLendingPage].
class DailyLendingBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDailyLendingDependencies();
    Get.lazyPut(() => DailyLendingController(repository: Get.find()));
  }
}

/// Dependencias para [BorrowerLoansPage].
class BorrowerLoansBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDailyLendingDependencies();
    Get.lazyPut(
      () => BorrowerLoansController(
        borrowerId: Get.parameters['borrowerId'] ?? '',
        repository: Get.find(),
      ),
    );
  }
}

/// Dependencias para [CreateLoanPage].
class CreateLoanBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDailyLendingDependencies();
    Get.lazyPut(
      () => CreateLoanController(
        borrowerId: Get.parameters['borrowerId'] ?? '',
        repository: Get.find(),
      ),
    );
  }
}

/// Dependencias para [LoanDetailPage].
class LoanDetailBinding extends Bindings {
  @override
  void dependencies() {
    _ensureDailyLendingDependencies();
    Get.lazyPut(
      () => LoanDetailController(
        loanId: Get.parameters['loanId'] ?? '',
        repository: Get.find(),
      ),
    );
  }
}

void _ensureSupplierDependencies() {
  if (!Get.isRegistered<OperationalExpenseRepository>()) {
    Get.lazyPut(
      () => OperationalExpenseRepository(
        service: Get.find<OperationalExpenseFirestoreService>(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
  }
}

/// Dependencias para [SuppliersPage].
class SuppliersBinding extends Bindings {
  @override
  void dependencies() {
    _ensureSupplierDependencies();
    Get.lazyPut(() => SuppliersController(repository: Get.find()));
  }
}

/// Dependencias para [CreateSupplierPage].
class CreateSupplierBinding extends Bindings {
  @override
  void dependencies() {
    _ensureSupplierDependencies();
    Get.lazyPut(
      () => CreateSupplierController(repository: Get.find()),
      fenix: true,
    );
  }
}

/// Dependencias para [OperationalExpensesPage].
class OperationalExpensesBinding extends Bindings {
  @override
  void dependencies() {
    _ensureSupplierDependencies();
    Get.lazyPut(
      () => OperationalExpensesListController(repository: Get.find()),
    );
  }
}

/// Dependencias para [QuarterExtractsPage] (extractos trimestrales PDF).
class QuarterExtractsBinding extends Bindings {
  @override
  void dependencies() {
    _ensureInventoryDependenciesForQuarterExtracts();
    Get.lazyPut(
      () => QuarterExtractsController(
        salesQuarterExtractRepository: SalesQuarterExtractRepository(
          salesRepository: Get.find(),
          userSessionStorage: UserSessionStorageService.instance,
        ),
        purchaseQuarterExtractRepository: PurchaseQuarterExtractRepository(
          purchaseRepository: Get.find(),
          userSessionStorage: UserSessionStorageService.instance,
        ),
      ),
      fenix: true,
    );
  }
}

void _ensureInventoryDependenciesForQuarterExtracts() {
  if (!Get.isRegistered<SalesRepository>()) {
    InventoryBinding().dependencies();
  }
}

/// Dependencias para [WeekSummaryPage] (resumen «Semana a semana»).
class WeekSummaryBinding extends Bindings {
  @override
  void dependencies() {
    _ensureSupplierDependencies();
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => WeekSummaryRepository(
        salesRepository: Get.find(),
        operationalExpenseRepository: Get.find(),
        productRepository: Get.find(),
        financialRepository: Get.find(),
        debtRepository: Get.find(),
      ),
    );
    Get.lazyPut(
      () => WeekSummaryController(
        repository: Get.find(),
        financialRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
    );
  }
}

/// Arqueo de inventario por periodo.
class InventoryPeriodBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProductRepository>()) {
      Get.lazyPut(
        () => ProductRepository(
          productService: Get.find(),
          userSessionStorage: UserSessionStorageService.instance,
        ),
      );
    }
    if (!Get.isRegistered<PurchaseRepository>()) {
      Get.lazyPut(
        () => PurchaseRepository(
          purchaseService: Get.find(),
          userSessionStorage: UserSessionStorageService.instance,
        ),
      );
    }
    Get.lazyPut(
      () => InventoryPeriodRepository(
        periodService: Get.find(),
        purchaseRepository: Get.find(),
        productRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
    );
    Get.lazyPut(
      () => InventoryPeriodController(
        repository: Get.find(),
        productRepository: Get.find(),
      ),
    );
  }
}

/// Historial de retiros / reinversiones del dueño (Semana a semana).
class OwnerProfitDispositionHistoryBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => OwnerProfitDispositionHistoryController(repository: Get.find()),
    );
  }
}

/// Dependencias para [RegisterOperationalExpenseSheet] / alta de gasto.
class RegisterOperationalExpenseBinding extends Bindings {
  @override
  void dependencies() {
    _ensureSupplierDependencies();
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => RegisterOperationalExpenseController(repository: Get.find()),
      fenix: true,
    );
  }
}

/// Dependencias para [SupplierDetailPage].
class SupplierDetailBinding extends Bindings {
  @override
  void dependencies() {
    _ensureSupplierDependencies();
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => SupplierDetailController(
        supplierId: Get.parameters['supplierId'] ?? '',
        repository: Get.find(),
      ),
    );
  }
}

/// Dependencias para [BalanceTransferPage].
///
/// Garantiza [FinancialRepository] y [FinancialAccountsController] si la ruta se
/// abre sin haber pasado por [InventoryBinding] (p. ej. deep-link autenticado).
class BalanceTransferBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(() => BalanceTransferController(repository: Get.find()));
  }
}

/// Dependencias para [BalanceTransferHistoryPage].
class BalanceTransferHistoryBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(() => BalanceTransferHistoryController(repository: Get.find()));
  }
}

/// Dependencias para [AccountBalanceCreditPage].
class AccountBalanceCreditBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(() => AccountBalanceCreditController(repository: Get.find()));
  }
}

/// Dependencias para [AccountBalanceCreditHistoryPage].
class AccountBalanceCreditHistoryBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => AccountBalanceCreditHistoryController(repository: Get.find()),
    );
  }
}

/// Dependencias para [CreateProductPage] (configurar producto Fase 1).
/// Dependencias para [CreateAssistantPage].
class CreateAssistantBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(() => CreateAssistantController(authRepository: Get.find()));
  }
}

/// Dependencias para [AssistantsManagementPage].
class AssistantsManagementBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => AssistantsManagementController(
        userProfileRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
    );
  }
}

class CreateProductBinding extends Bindings {
  @override
  void dependencies() {
    _ensureProductCatalogDependencies();

    // Instancia nueva por visita: evita reutilizar borrador de edición (fenix/lazyPut).
    if (Get.isRegistered<ProductConfigureController>() ||
        Get.isPrepared<ProductConfigureController>()) {
      Get.delete<ProductConfigureController>(force: true);
    }

    final routeProductId = Get.parameters['productId']?.trim();
    final isEditRoute =
        routeProductId != null && routeProductId.isNotEmpty;

    String? productId;
    ProductModel? initialProduct;

    if (isEditRoute) {
      productId = routeProductId;
      final args = Get.arguments;
      if (args is ProductModel) {
        initialProduct = args;
        if (args.id.trim().isNotEmpty) {
          productId = args.id.trim();
        }
      } else if (args is String && args.trim().isNotEmpty) {
        productId = args.trim();
      }
    }

    Get.put(
      ProductConfigureController(
        productRepository: Get.find(),
        productId: productId,
        initialProduct: initialProduct,
      ),
      permanent: false,
    );
  }
}

void _ensureProductCatalogDependencies() {
  if (!Get.isRegistered<FirebaseService>()) {
    Get.lazyPut(() => FirebaseService(), fenix: true);
  }
  if (!Get.isRegistered<ProductFirestoreService>()) {
    Get.lazyPut(
      () => ProductFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<ProductRepository>()) {
    Get.lazyPut(
      () => ProductRepository(
        productService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
  }
}

void _ensureFinancialDependenciesForBalanceTransfer() {
  if (!Get.isRegistered<FinancialFirestoreService>()) {
    Get.lazyPut(
      () => FinancialFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<FinancialRepository>()) {
    Get.lazyPut(
      () => FinancialRepository(
        service: Get.find<FinancialFirestoreService>(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
  }
  if (!Get.isRegistered<FinancialAccountsController>()) {
    Get.put(
      FinancialAccountsController(repository: Get.find()),
      permanent: true,
    );
  }
}

/// Dependencias para [CashShiftPage] (deep-link sin pasar por home).
class CashShiftBinding extends Bindings {
  @override
  void dependencies() {
    _ensureCashShiftDependencies();
  }
}

void _ensureCashShiftDependencies() {
  if (!Get.isRegistered<FirebaseService>()) {
    Get.lazyPut(() => FirebaseService(), fenix: true);
  }
  if (!Get.isRegistered<CashShiftLedgerService>()) {
    Get.lazyPut(
      () => CashShiftLedgerService(firebaseService: Get.find()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<CashShiftFirestoreService>()) {
    Get.lazyPut(
      () => CashShiftFirestoreService(firebaseService: Get.find()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<CashShiftRepository>()) {
    Get.lazyPut(
      () => CashShiftRepository(
        service: Get.find(),
        ledgerService: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      fenix: true,
    );
  }
  _ensureFinancialDependenciesForBalanceTransfer();
  if (!Get.isRegistered<CashShiftController>()) {
    Get.put(
      CashShiftController(
        repository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      permanent: true,
    );
  }
  if (!Get.isRegistered<CashCloseReminderController>()) {
    Get.put(
      CashCloseReminderController(
        userProfileRepository: Get.find(),
        userSessionStorage: UserSessionStorageService.instance,
      ),
      permanent: true,
    );
  }
}

/// Dependencias para [ReleaseNotesHistoryPage].
class ReleaseNotesHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ReleaseNotesHistoryController.new);
  }
}

/// Dependencias para [HelpPage].
class HelpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(HelpController.new);
  }
}

/// Dependencias para [BusinessSettingsPage].
class BusinessSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => BusinessSettingsController(
        userProfileRepository: Get.find<UserProfileRepository>(),
      ),
    );
  }
}
