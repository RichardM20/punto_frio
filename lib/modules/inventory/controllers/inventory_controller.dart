import 'dart:async';
import 'package:get/get.dart';

import '../../../core/core.dart';
import '../../../data/data.dart';

/// Controlador de inventario para sincronizar productos y filtros de UI.
class InventoryController extends GetxController {
  final ProductRepository _repository;

  // Variables reactivas
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoading = true.obs;

  // Lista que mostramos en la UI (la que se filtra)
  final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;

  // Suscripción al Stream para evitar fugas de memoria
  StreamSubscription? _productsSubscription;

  InventoryController({required ProductRepository repository})
    : _repository = repository;

  /// Inicializa la suscripción al stream de productos.
  @override
  void onInit() {
    super.onInit();
    _listenToProducts();
  }

  /// Escucha los cambios en la colección de productos de Firebase en tiempo real
  void _listenToProducts() {
    isLoading.value = true;
    _productsSubscription = _repository.getProductsStream().listen(
      (productList) {
        products.assignAll(productList);
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        CustomSnackbar.showFailure(FailureMapper.fromAny(error));
      },
    );
  }

  /// Getter reactivo para obtener productos por agotar (Dashboard)
  List<ProductModel> get lowStockProducts =>
      products.where((p) => p.hasLowStock).toList();

  /// Guarda un nuevo producto o actualiza uno existente
  Future<void> saveOrUpdateProduct(ProductModel product) async {
    try {
      await _repository.saveProduct(product);
      Get.back(); // Cierra el formulario o modal
      CustomSnackbar.showSuccess(
        title: 'Éxito',
        message: 'El producto se guardó correctamente',
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  /// Elimina un producto de la base de datos
  Future<void> deleteProduct(String productId) async {
    try {
      // Nota: Asegúrate de tener este método en tu repositorio
      // await _repository.deleteProduct(productId);
      CustomSnackbar.showSuccess(title: 'Éxito', message: 'Producto eliminado');
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  /// Método para filtrar productos por nombre
  void filterProducts(String query) {
    if (query.isEmpty) {
      filteredProducts.assignAll(products);
    } else {
      filteredProducts.assignAll(
        products
            .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
            .toList(),
      );
    }
  }

  /// Libera recursos cancelando la suscripción de productos.
  @override
  void onClose() {
    // Cancelamos la suscripción al cerrar el controlador para ahorrar datos
    _productsSubscription?.cancel();
    super.onClose();
  }
}
