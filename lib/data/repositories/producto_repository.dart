import 'package:punto_frio_donde_angel/core/core.dart';

import '../models/models.dart';
import '../services/services.dart';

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

  /// Retorna el stream de productos mapeando JSON a `ProductModel`.
  Stream<List<ProductModel>> getProductsStream() {
    return _productService.streamProducts(_userSessionStorage.userId).map((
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
          userId: _userSessionStorage.userId,
        );
      } else {
        await _productService.updateProduct(
          productId: product.id,
          data: data,
          userId: _userSessionStorage.userId,
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
