import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador del flujo de compras/surtido para aumentar inventario.
class PurchaseController extends GetxController {
  final PurchaseRepository _repository;

  // Lista de items a ingresar al inventario
  final RxList<CartItemModel> purchaseItems = <CartItemModel>[].obs;
  final RxBool isProcessing = false.obs;

  PurchaseController({required PurchaseRepository repository})
    : _repository = repository;

  /// Agrega un producto al carrito de compra con costo unitario/capturado.
  void addProductToPurchase(
    ProductModel product,
    UnitType type,
    int quantity,
    int cost,
  ) {
    purchaseItems.add(
      CartItemModel(
        product: product,
        unitType: type,
        temperature: Temperature.ambient,
        quantity: quantity,
        cost: cost,
      ),
    );
  }

  /// Calcula el costo total de los items cargados en la compra.
  int get totalPurchaseCost =>
      purchaseItems.fold(0, (sum, item) => sum + (item.cost ?? 0));

  /// Elimina un ítem del carrito de compra por índice.
  void removeItem(int index) => purchaseItems.removeAt(index);

  /// Confirma la compra y delega la adición de `stockUnits` al repositorio.
  Future<void> confirmPurchase() async {
    if (purchaseItems.isEmpty) return;
    try {
      isProcessing.value = true;
      // Aquí llamarías al método del repositorio que creamos antes
      await _repository.savePurchase(purchaseItems.toList());
      purchaseItems.clear();
      Get.back(); // Volver al inventario
      CustomSnackbar.showSuccess(
        title: 'Éxito',
        message: 'Inventario actualizado',
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isProcessing.value = false;
    }
  }
}
