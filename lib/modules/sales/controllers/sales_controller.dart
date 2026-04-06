import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador del flujo de ventas y gestión del carrito actual.
class SalesController extends GetxController {
  final SalesRepository _repository;

  // El "Carrito" de la venta actual
  // Usamos un mapa para manejar: Producto -> Cantidad

  // Selección de temperatura y presentación para la venta actual
  final selectedTemp = Rx<Temperature>(Temperature.cold); // 'fria' o 'clima'
  final selectedType = Rx<UnitType>(UnitType.unit); // 'unit', 'sixpack', 'box'

  // Ahora el carrito es una lista de items configurados
  final RxList<CartItemModel> cart = <CartItemModel>[].obs;

  final RxBool isProcessing = false.obs;

  SalesController({required SalesRepository repository})
    : _repository = repository;

  /// Agrega un producto al carrito con la configuración actual de los chips
  /// (o la configuración por defecto)
  void addToCart({
    required ProductModel product,
    required UnitType type,
    required Temperature temp,
  }) {
    // Buscamos si ya existe ese mismo producto con ESA MISMA configuración
    final index = cart.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.unitType == type &&
          item.temperature == temp,
    );

    if (index != -1) {
      cart[index].quantity += 1;
      cart.refresh(); // Notificamos a GetX del cambio interno
    } else {
      cart.add(
        CartItemModel(product: product, unitType: type, temperature: temp),
      );
    }
  }

  /// Remueve una unidad o elimina el item si llega a cero
  void decreaseQuantity(int index) {
    if (cart[index].quantity > 1) {
      cart[index].quantity -= 1;
      cart.refresh();
    } else {
      cart.removeAt(index);
    }
  }

  /// Calcula el total sumando los subtotales de cada item
  int get totalSales => cart.fold(0, (sum, item) => sum + item.subtotal);

  /// Confirma la venta y delega el ajuste de stock en el repositorio.
  ///
  /// La deducción real de inventario ocurre en `saveSale` usando
  /// `unitsToDeduct` por item (unidades individuales de `stockUnits`).
  Future<void> confirmSale() async {
    if (cart.isEmpty) {
      CustomSnackbar.showError(
        title: 'Carrito vacío',
        message: 'Agrega productos',
      );
      return;
    }

    try {
      isProcessing.value = true;

      // La lógica de deducción ahora vive dentro de cada CartItemModel
      await _repository.saveSale(cart, totalSales);

      CustomSnackbar.showSuccess(
        title: 'Venta Exitosa',
        message: 'Inventario actualizado',
      );
      cart.clear();
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isProcessing.value = false;
    }
  }
}
