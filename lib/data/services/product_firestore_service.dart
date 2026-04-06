import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';

import 'firebase_service.dart';

/// Servicio Firestore enfocado en operaciones del catálogo de productos.
class ProductFirestoreService {
  final FirebaseService _firebaseService;

  /// Crea el servicio de productos con acceso a Firestore compartido.
  ProductFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  /// Stream de productos en tiempo real incluyendo `id` del documento.
  Stream<List<Map<String, dynamic>>> streamProducts() {
    final collectionRef = _firebaseService.firestore.collection(
      collectionNameProduct,
    );

    return collectionRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  /// Crea un producto nuevo en Firestore con id autogenerado.
  Future<void> addProduct(Map<String, dynamic> data) async {
    try {
      final docRef = _firebaseService.firestore
          .collection(collectionNameProduct)
          .doc();
      final newData = {...data, 'id': docRef.id};
      await docRef.set(newData);
    } catch (e, stack) {
      debugPrint('[ProductFirestoreService] error al crear producto: $e');
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Actualiza un producto existente por su id.
  Future<void> updateProduct(
    String productId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firebaseService.firestore
          .collection(collectionNameProduct)
          .doc(productId)
          .update(data);
    } catch (e, stack) {
      debugPrint('[ProductFirestoreService] error al actualizar producto: $e');
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
