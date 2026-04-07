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
    LoggerService.info(
      'PurchaseController',
      'Agregando producto a compra: ${product.name}, cantidad: $quantity, costo: $cost',
    );
    purchaseItems.add(
      CartItemModel(
        product: product,
        unitType: type,
        temperature: Temperature.ambient,
        quantity: quantity,
        cost: cost,
      ),
    );
    LoggerService.success(
      'PurchaseController',
      'Producto agregado a compra: ${product.name}',
    );
  }

  /// Calcula el costo total de los items cargados en la compra.
  int get totalPurchaseCost =>
      purchaseItems.fold(0, (sum, item) => sum + (item.cost ?? 0));

  /// Elimina un ítem del carrito de compra por índice.
  void removeItem(int index) {
    final productName = purchaseItems[index].product.name;
    LoggerService.warning(
      'PurchaseController',
      'Removiendo producto de compra: $productName',
    );
    purchaseItems.removeAt(index);
    LoggerService.info(
      'PurchaseController',
      'Producto removido de compra: $productName',
    );
  }

  /// Confirma la compra y delega la adición de `stockUnits` al repositorio.
  Future<void> confirmPurchase() async {
    if (purchaseItems.isEmpty) {
      LoggerService.warning(
        'PurchaseController',
        'Intento de compra con carrito vacío',
      );
      return;
    }

    LoggerService.info(
      'PurchaseController',
      'Confirmando compra de ${purchaseItems.length} items, costo total: $totalPurchaseCost',
    );
    try {
      isProcessing.value = true;
      // Aquí llamarías al método del repositorio que creamos antes
      await _repository.savePurchase(purchaseItems.toList());
      LoggerService.success(
        'PurchaseController',
        'Compra completada exitosamente, costo total: $totalPurchaseCost',
      );
      purchaseItems.clear();
      Get.back(); // Volver al inventario
      CustomSnackbar.showSuccess(
        title: 'Éxito',
        message: 'Inventario actualizado',
      );
    } catch (e) {
      LoggerService.error(
        'PurchaseController',
        'Error en confirmación de compra',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isProcessing.value = false;
    }
  }
}
