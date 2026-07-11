import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/routes/app_pages.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/controllers/inventory_period_controller.dart';

/// Navega a la pantalla de arqueo (conteo físico en un solo paso).
void startInventoryPeriodFlow(InventoryPeriodController controller) {
  if (controller.submitting.value) return;
  Get.toNamed(Routes.INVENTORY_PERIOD_COUNT);
}
