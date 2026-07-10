import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/actions/open_inventory_period_sheets.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/controllers/inventory_period_controller.dart';

/// Flujo de apertura de arqueo desde la pantalla principal.
void startInventoryPeriodOpenFlow(InventoryPeriodController controller) {
  if (controller.submitting.value) return;
  openInventoryPeriodOpenSheet(
    products: controller.products.toList(),
    initialUnits: controller.stockUnitsByProductId(),
    isSubmitting: controller.submitting.value,
    onConfirm: (units) async {
      await controller.submitOpenPeriod(units);
      _dismissProductCountCapture();
    },
  );
}

/// Flujo de cierre con diálogo de carga antes de persistir.
Future<void> startInventoryPeriodCloseFlow(
  InventoryPeriodController controller,
) async {
  if (controller.submitting.value || controller.openPeriod.value == null) return;

  openInventoryPeriodCloseSheet(
    products: controller.products.toList(),
    initialUnits: controller.stockUnitsByProductId(),
    isSubmitting: controller.submitting.value,
    onConfirm: (units, discountCop) async {
      _dismissProductCountCapture();
      Get.dialog<void>(
        const CustomLoadingDialog(
          body: AsyncLoadingDialogContent(
            title: 'Cerrando arqueo…',
            subtitle: 'Calculando compras y resumen del periodo.',
          ),
        ),
        barrierDismissible: false,
      );
      try {
        await controller.submitClosePeriod(
          closingUnits: units,
          periodDiscountCop: discountCop,
        );
      } finally {
        if (Get.isDialogOpen == true) Get.back<void>();
      }
    },
  );
}

void _dismissProductCountCapture() {
  if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
    Get.back<void>();
  }
}
