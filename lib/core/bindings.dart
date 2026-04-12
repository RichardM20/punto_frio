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

    Get.put(AuthController(authRepository: Get.find()), permanent: true);
  }
}

class InventoryBinding extends Bindings {
  @override
  void dependencies() {
    //Se obtienen los datos del usuario desde firebase.
    final authService = Get.find<AuthFirebaseService>();
    final userId = authService.currentUser?.uid ?? '';
    final userName = authService.currentUser?.displayName ?? '';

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
  }
}
