import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Servicio Firestore enfocado en operaciones del catálogo de productos.
class ProductFirestoreService {
  final FirebaseService _firebaseService;

  /// Crea el servicio de productos con acceso a Firestore compartido.
  ProductFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  /// Stream de productos en tiempo real incluyendo `id` del documento.
  Stream<List<Map<String, dynamic>>> streamProducts(String userId) {
    final collectionRef = _firebaseService.firestore
        .collection(collectionNameProduct)
        .where('user_id', isEqualTo: userId);

    return collectionRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // Copia explícita: en web el mapa de `doc.data()` no debe mutarse; además
        // garantiza un `Map<String, dynamic>` válido para `ProductModel.fromFirestore`.
        return <String, dynamic>{...doc.data(), 'id': doc.id};
      }).toList();
    });
  }

  /// Lee un producto por id; `null` si no existe.
  Future<Map<String, dynamic>?> fetchProductById({
    required String productId,
    required String userId,
  }) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameProduct)
          .doc(productId)
          .get();
      if (!snap.exists) return null;
      final data = snap.data();
      if (data == null) return null;
      final owner = (data['user_id'] as String? ?? '').trim();
      if (owner.isNotEmpty && owner != userId) return null;
      return <String, dynamic>{...data, 'id': snap.id};
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lee una sola vez el catálogo del usuario (sin suscripción).
  ///
  /// Uso: agregados que necesitan costo vigente (p. ej. CMV en resumen semanal).
  Future<List<Map<String, dynamic>>> fetchProductsSnapshot(String userId) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameProduct)
          .where('user_id', isEqualTo: userId)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Crea un producto nuevo en Firestore con id autogenerado.
  Future<void> addProduct({
    required Map<String, dynamic> data,
    required String userId,
  }) async {
    try {
      final docRef = _firebaseService.firestore
          .collection(collectionNameProduct)
          .doc();
      final newData = {...data, 'id': docRef.id, 'user_id': userId};
      await docRef.set(newData);
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Actualiza un producto existente por su id.
  Future<void> updateProduct({
    required String productId,
    required Map<String, dynamic> data,
    required String userId,
  }) async {
    try {
      final ref = _firebaseService.firestore
          .collection(collectionNameProduct)
          .doc(productId);
      final snap = await ref.get();
      if (!snap.exists) {
        throw const ValidationFailure('El producto no existe.');
      }
      final owner = (snap.data()?['user_id'] as String? ?? '').trim();
      if (owner.isNotEmpty && owner != userId) {
        throw const ValidationFailure(
          'No puedes actualizar un producto de otro usuario.',
        );
      }
      await ref.update(data);
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
