import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Mapea payloads de documentos de inventario a [ProductModel].
///
/// Concentra el criterio de [ProductModel.fromFirestore] fuera de los
/// `*FirestoreService` para que el servicio se centre en lectura/escritura
/// Firestore; los repositorios pueden delegar aquí si necesitan el mismo
/// contrato sin duplicar lógica.
class ProductFirestoreMapper {
  ProductFirestoreMapper._();

  /// Construye un producto desde `data()` de un documento y su id de doc.
  static ProductModel fromMap(Map<String, dynamic> data, String productId) {
    return ProductModel.fromFirestore(data, productId);
  }
}
