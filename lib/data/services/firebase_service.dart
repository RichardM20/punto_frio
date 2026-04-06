import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';

const collectionNameProduct = 'products';
const collectionNameSales = 'sales';
const collectionNameSalesDetail = 'details';
const collectionNamePurchases = 'purchases';

class FirebaseService {
  final FirebaseFirestore _firestore;

  /// Expone la instancia de Firestore para escenarios internos controlados.
  FirebaseFirestore get firestore => _firestore;

  /// Crea el servicio usando una instancia inyectada o la instancia global.
  FirebaseService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Ejecuta una transacción atómica.
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) transactionHandler,
  ) async {
    try {
      return await _firestore.runTransaction<T>(transactionHandler);
    } catch (e, stack) {
      debugPrint('[FirebaseService] error en transacción: $e');
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
