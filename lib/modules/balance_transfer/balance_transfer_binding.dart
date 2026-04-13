import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../financial/controllers/financial_accounts_controller.dart';
import 'controllers/balance_transfer_controller.dart';

/// Dependencias para [BalanceTransferPage].
///
/// Garantiza [FinancialRepository] y [FinancialAccountsController] si la ruta se abre
/// sin haber pasado por [InventoryBinding] (p. ej. enlace directo estando autenticado).
class BalanceTransferBinding extends Bindings {
  @override
  void dependencies() {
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
    Get.lazyPut(
      () => BalanceTransferController(repository: Get.find()),
    );
  }
}
