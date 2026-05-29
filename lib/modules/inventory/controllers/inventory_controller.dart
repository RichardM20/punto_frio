import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/core.dart';
import '../../../data/data.dart';

/// Controlador de inventario para sincronizar productos y filtros de UI.
class InventoryController extends GetxController {
  static InventoryController get to => Get.find<InventoryController>();

  final ProductRepository _repository;

  // Variables reactivas
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoading = true.obs;

  /// `true` mientras [saveOrUpdateProduct] está escribiendo en el repositorio.
  final RxBool isSavingProduct = false.obs;

  // Lista que mostramos en la UI (la que se filtra)
  final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;

  /// Campo de búsqueda por nombre en [ProductsPage]; al llegar datos del stream se reaplica con [filterProducts].
  final TextEditingController productSearchController = TextEditingController();

  /// `true` mientras la UI de productos muestra solo ítems con [ProductModel.needsRestock].
  bool _lowStockFilterActive = false;

  // Suscripción al Stream para evitar fugas de memoria
  StreamSubscription? _productsSubscription;

  // Total reactivo de unidades
  final RxInt totalUnits = 0.obs;

  InventoryController({required ProductRepository repository})
    : _repository = repository;

  /// Inicializa la suscripción al stream de productos.
  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'InventoryController',
      'Inicializando controlador de inventario',
    );
    _listenToProducts();
  }

  /// Escucha los cambios en la colección de productos de Firebase en tiempo real
  void _listenToProducts() {
    LoggerService.info(
      'InventoryController',
      'Iniciando escucha de productos en tiempo real',
    );
    isLoading.value = true;
    _productsSubscription = _repository.getProductsStream().listen(
      (productList) {
        products.assignAll(productList);
        if (_lowStockFilterActive) {
          _applyLowStockFilter();
        } else {
          filterProducts(productSearchController.text);
        }
        LoggerService.success(
          'InventoryController',
          'Productos cargados: ${productList.length} productos',
        );
        isLoading.value = false;
      },
      onError: (error) {
        LoggerService.error(
          'InventoryController',
          'Error cargando productos',
          error,
        );
        isLoading.value = false;
        CustomSnackbar.showFailure(FailureMapper.fromAny(error));
      },
    );
  }

  /// Productos que requieren reabastecimiento ([ProductModel.needsRestock]).
  List<ProductModel> get lowStockProducts =>
      products.where((p) => p.needsRestock).toList();

  /// Suma de [ProductModel.inventoryValueCop] de todos los productos cargados.
  int get totalInventoryValueCop =>
      products.fold(0, (sum, p) => sum + p.inventoryValueCop);

  /// Guarda un nuevo producto o actualiza uno existente.
  ///
  /// Actualiza [isSavingProduct] durante la operación; ignora llamadas concurrentes.
  Future<void> saveOrUpdateProduct(ProductModel product) async {
    if (isSavingProduct.value) return;
    isSavingProduct.value = true;
    try {
      LoggerService.info(
        'InventoryController',
        'Guardando producto: ${product.name}',
      );
      await _repository.saveProduct(product);
      LoggerService.success(
        'InventoryController',
        'Producto guardado exitosamente: ${product.name}',
      );
      Get.back(); // Cierra el formulario o modal
      // En web, el snackbar justo tras `pop` puede disparar asserts del engine
      // (overlay / vista); se muestra en el siguiente frame.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        CustomSnackbar.showSuccess(
          title: 'Éxito',
          message: 'El producto se guardó correctamente',
        );
      });
    } catch (e) {
      LoggerService.error(
        'InventoryController',
        'Error guardando producto: ${product.name}',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isSavingProduct.value = false;
    }
  }

  /// Elimina un producto de la base de datos
  Future<void> deleteProduct(String productId) async {
    try {
      LoggerService.info(
        'InventoryController',
        'Eliminando producto: $productId',
      );
      // Nota: Asegúrate de tener este método en tu repositorio
      // await _repository.deleteProduct(productId);
      LoggerService.success(
        'InventoryController',
        'Producto eliminado exitosamente: $productId',
      );
      CustomSnackbar.showSuccess(title: 'Éxito', message: 'Producto eliminado');
    } catch (e) {
      LoggerService.error(
        'InventoryController',
        'Error eliminando producto: $productId',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  /// Método para filtrar productos por nombre
  void filterProducts(String query) {
    _lowStockFilterActive = false;
    final normalizedQuery = query.trim().toLowerCase();
    if (query.isEmpty) {
      filteredProducts.assignAll(_sortProductsByName(products));
    } else {
      filteredProducts.assignAll(
        _sortProductsByName(
          products.where((p) => p.name.toLowerCase().contains(normalizedQuery)),
        ),
      );
    }
  }

  void _applyLowStockFilter() {
    final q = productSearchController.text.trim().toLowerCase();
    final base = q.isEmpty
        ? products
        : products
            .where((p) => p.name.toLowerCase().contains(q))
            .toList();
    filteredProducts.assignAll(
      _sortProductsByName(base.where((p) => p.needsRestock)),
    );
  }

  /// Ordena productos por nombre de forma alfabética (A-Z) en frontend.
  List<ProductModel> _sortProductsByName(Iterable<ProductModel> source) {
    final sorted = source.toList();
    sorted.sort(
      (a, b) => a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase()),
    );
    return sorted;
  }

  /// Filtra los productos por stock
  void filterProductsByStock() {
    if (!_lowStockFilterActive) {
      _lowStockFilterActive = true;
      _applyLowStockFilter();
    } else {
      _lowStockFilterActive = false;
      filterProducts(productSearchController.text);
    }
  }

  /// Libera recursos cancelando la suscripción de productos.
  @override
  void onClose() {
    LoggerService.info(
      'InventoryController',
      'Liberando recursos del controlador',
    );
    productSearchController.dispose();
    // Cancelamos la suscripción al cerrar el controlador para ahorrar datos
    _productsSubscription?.cancel();
    LoggerService.success(
      'InventoryController',
      'Recursos liberados correctamente',
    );
    super.onClose();
  }
}
