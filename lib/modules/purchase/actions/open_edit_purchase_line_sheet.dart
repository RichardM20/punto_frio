import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/add_purchase_line_sheet.dart';

/// Abre el sheet de surtido en modo edición para la línea [index] del carrito.
void openEditPurchaseLineSheet(int index) {
  final items = PurchaseController.to.purchaseItems;
  if (index < 0 || index >= items.length) return;
  final line = items[index];
  openAddPurchaseLineSheet(
    line.product,
    editCartIndex: index,
    initialQuantity: line.quantity,
    initialCostCop: line.cost ?? 0,
    initialPresentationId: line.salePresentationId,
  );
}
