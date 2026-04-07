import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../models/models.dart';
import 'firebase_service.dart';

/// Servicio Firestore para registrar compras y sumar inventario.
class PurchaseFirestoreService {
  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Crea el servicio de compras con acceso a Firestore compartido.
  PurchaseFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  /// Registra una compra y aumenta `stockUnits` de los productos surtidos.
  Future<void> registerPurchase({
    required List<CartItemModel> items,
    required String userId,
    required String userName,
  }) async {
    try {
      _stockMovementService.validateItems(items);
      final unitsByProduct = _stockMovementService.aggregateUnitsByProduct(
        items,
      );

      final batch = _firebaseService.firestore.batch();
      final purchaseRef = _firebaseService.firestore
          .collection(collectionNamePurchases)
          .doc();

      batch.set(purchaseRef, {
        'user_id': userId,
        'user_name': userName,
        'total_cost': items.fold(0, (sumw, item) => sumw + item.subtotal),
        'date': FieldValue.serverTimestamp(),
        'items_count': items.length,
        'description': items
            .map((e) => '${e.quantity}x ${e.product.name}')
            .join(', '),
      });

      for (final movement in unitsByProduct.entries) {
        final productRef = _firebaseService.firestore
            .collection(collectionNameProduct)
            .doc(movement.key);

        // En compra se suma stock físico.
        batch.update(productRef, {
          'stockUnits': FieldValue.increment(movement.value),
        });
      }

      await batch.commit();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
