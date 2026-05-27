import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Repositorio del catálogo de productos (persistencia y stream).
class ProductRepository {
  final ProductFirestoreService _productService;
  final UserSessionStorageService _userSessionStorage;

  /// Crea el repositorio con su servicio de catálogo.
  ProductRepository({
    required ProductFirestoreService productService,
    required UserSessionStorageService userSessionStorage,
  }) : _productService = productService,
       _userSessionStorage = userSessionStorage;

  /// Lectura puntual del catálogo (p. ej. CMV en resumen semanal).
  Future<List<ProductModel>> fetchProductsOnce() async {
    final maps = await _productService.fetchProductsSnapshot(
      _userSessionStorage.businessUserId,
    );
    return maps
        .map((m) => ProductModel.fromFirestore(m, m['id'] as String? ?? ''))
        .toList();
  }

  /// Producto puntual por id (edición configurable).
  Future<ProductModel?> fetchProductById(String productId) async {
    final map = await _productService.fetchProductById(
      productId: productId,
      userId: _userSessionStorage.businessUserId,
    );
    if (map == null) return null;
    return ProductModel.fromFirestore(map, map['id'] as String? ?? productId);
  }

  /// Retorna el stream de productos mapeando JSON a `ProductModel`.
  Stream<List<ProductModel>> getProductsStream() {
    return _productService.streamProducts(_userSessionStorage.businessUserId).map((
      snapshotList,
    ) {
      return snapshotList.map<ProductModel>((json) {
        final id = json['id'] as String? ?? '';
        return ProductModel.fromFirestore(json, id);
      }).toList();
    });
  }

  /// Guarda un producto nuevo o actualiza uno existente.
  ///
  /// Si `product.id` está vacío se crea documento nuevo; de lo contrario
  /// se actualiza el documento existente.
  Future<void> saveProduct(ProductModel product) async {
    try {
      final data = product.toFirestore();

      if (product.id.isEmpty) {
        await _productService.addProduct(
          data: data,
          userId: _userSessionStorage.businessUserId,
        );
      } else {
        await _productService.updateProduct(
          productId: product.id,
          data: data,
          userId: _userSessionStorage.businessUserId,
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
