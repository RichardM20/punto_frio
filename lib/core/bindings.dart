import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/services/services.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import '../modules/modules.dart';

class MainBindings extends Bindings {
  @override
  void dependencies() {
    // Proveemos servicios de acceso a datos, repositorios y controlador raíz.
    Get.lazyPut(() => AuthRepository(authService: Get.find()), fenix: true);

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
      () => DebtFirestoreService(
        firebaseService: Get.find(),
        stockMovementService: Get.find(),
      ),
      fenix: true,
    );

    Get.put(AuthController(authRepository: Get.find()), permanent: true);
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
    _deleteIfPreparedOrRegistered<HomeController>();

    _deleteIfPreparedOrRegistered<ProductRepository>();
    _deleteIfPreparedOrRegistered<SalesRepository>();
    _deleteIfPreparedOrRegistered<PurchaseRepository>();
    _deleteIfPreparedOrRegistered<FinancialRepository>();
    _deleteIfPreparedOrRegistered<DebtRepository>();
    _deleteIfPreparedOrRegistered<DebtsController>();
    _deleteIfPreparedOrRegistered<CreateDebtController>();
    _deleteIfPreparedOrRegistered<DebtDetailController>();
  }

  static void _deleteIfPreparedOrRegistered<T>() {
    if (Get.isRegistered<T>() || Get.isPrepared<T>()) {
      Get.delete<T>(force: true);
    }
  }

  @override
  void dependencies() {
    //Se obtienen los datos del usuario desde firebase.
    final authService = Get.find<AuthFirebaseService>();
    final userId = authService.currentUser?.uid ?? '';
    final userName = authService.currentUser?.displayName ?? '';

    // Garantiza que cada login construya repos/controladores con el usuario
    // actual y no con factories residuales de una sesión anterior.
    clearUserSessionDependencies();

    Get.lazyPut(
      () => ProductRepository(productService: Get.find(), userId: userId),
      fenix: true,
    );
    Get.lazyPut(
      () => SalesRepository(
        salesService: Get.find(),
        userId: userId,
        userName: userName,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => PurchaseRepository(
        purchaseService: Get.find(),
        userId: userId,
        userName: userName,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => FinancialRepository(
        service: Get.find(),
        userId: userId,
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => DebtRepository(
        debtFirestoreService: Get.find(),
        userId: userId,
      ),
      fenix: true,
    );
    Get.lazyPut(() => HomeController(), fenix: true);

    Get.put(
      FinancialAccountsController(repository: Get.find()),
      permanent: true,
    );

    // Proveemos el servicio, repositorio y controlador
    Get.put(InventoryController(repository: Get.find()));
    Get.lazyPut(() => SalesController(repository: Get.find()), fenix: true);
    Get.lazyPut(() => HistoryController(repository: Get.find()), fenix: true);
    Get.lazyPut(() => PurchaseController(repository: Get.find()), fenix: true);
    Get.lazyPut(
      () => PurchaseHistoryController(repository: Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => DebtsController(repository: Get.find()), fenix: true);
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
        authService: Get.find(),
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
    final auth = Get.find<AuthFirebaseService>();
    Get.lazyPut(
      () => DebtDetailController(
        debtId: Get.parameters['debtId'] ?? '',
        repository: Get.find(),
        userId: auth.currentUser?.uid ?? '',
      ),
    );
  }
}

void _ensureDebtDependencies() {
  _ensureFinancialDependenciesForBalanceTransfer();
  if (!Get.isRegistered<DebtRepository>()) {
    final authService = Get.find<AuthFirebaseService>();
    final userId = authService.currentUser?.uid ?? '';
    Get.lazyPut(
      () => DebtRepository(
        debtFirestoreService: Get.find(),
        userId: userId,
      ),
      fenix: true,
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
    Get.lazyPut(
      () => BalanceTransferController(repository: Get.find()),
    );
  }
}

/// Dependencias para [BalanceTransferHistoryPage].
class BalanceTransferHistoryBinding extends Bindings {
  @override
  void dependencies() {
    _ensureFinancialDependenciesForBalanceTransfer();
    Get.lazyPut(
      () => BalanceTransferHistoryController(repository: Get.find()),
    );
  }
}

void _ensureFinancialDependenciesForBalanceTransfer() {
  if (!Get.isRegistered<FinancialRepository>()) {
    final authService = Get.find<AuthFirebaseService>();
    final userId = authService.currentUser?.uid ?? '';
    Get.lazyPut(
      () => FinancialRepository(
        service: Get.find<FinancialFirestoreService>(),
        userId: userId,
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
