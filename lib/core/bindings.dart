import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/services/services.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import '../modules/modules.dart';

class MainBindings extends Bindings {
  @override
  void dependencies() {
    // Proveemos servicios de acceso a datos, repositorios y controlador raíz.
    Get.lazyPut(() => StockMovementService());
    Get.lazyPut(() => FirebaseService());
    Get.lazyPut(() => ProductFirestoreService(firebaseService: Get.find()));
    Get.lazyPut(
      () => SalesFirestoreService(
        firebaseService: Get.find(),
        stockMovementService: Get.find(),
      ),
    );
    Get.lazyPut(
      () => PurchaseFirestoreService(
        firebaseService: Get.find(),
        stockMovementService: Get.find(),
      ),
    );
    Get.lazyPut(() => ProductRepository(productService: Get.find()));
    Get.lazyPut(() => SalesRepository(salesService: Get.find()));
    Get.lazyPut(() => PurchaseRepository(purchaseService: Get.find()));
    Get.lazyPut(() => HomeController());
  }
}

class InventoryBinding extends Bindings {
  @override
  void dependencies() {
    // Proveemos el servicio, repositorio y controlador
    Get.put(InventoryController(repository: Get.find()));
    Get.put(SalesController(repository: Get.find()));
    Get.put(HistoryController(repository: Get.find()));
    Get.put(PurchaseController(repository: Get.find()));
  }
}
