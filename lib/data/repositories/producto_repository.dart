import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Repositorio del catálogo de productos (persistencia y stream).
class ProductRepository {
  final ProductFirestoreService _productService;

  /// Crea el repositorio con su servicio de catálogo.
  ProductRepository({required ProductFirestoreService productService})
    : _productService = productService;

  /// Retorna el stream de productos mapeando JSON a `ProductModel`.
  Stream<List<ProductModel>> getProductsStream() {
    return _productService.streamProducts().map((snapshotList) {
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
        await _productService.addProduct(data);
      } else {
        await _productService.updateProduct(product.id, data);
      }
    } catch (e) {
      debugPrint('[ProductRepository] guardarProducto error: $e');
      rethrow;
    }
  }
}
