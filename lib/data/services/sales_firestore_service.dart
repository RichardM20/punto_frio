import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../models/models.dart';
import 'firebase_service.dart';

/// Servicio Firestore enfocado en persistencia y consulta de ventas.
class SalesFirestoreService {
  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Crea el servicio de ventas con acceso a Firestore compartido.
  SalesFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  /// Guarda una venta completa con sus detalles y deduce inventario por lote.
  Future<void> saveSale(List<CartItemModel> items, int total) async {
    try {
      _stockMovementService.validateItems(items);
      final unitsByProduct = _stockMovementService.aggregateUnitsByProduct(
        items,
      );
      final currentStockByProduct = await _loadCurrentStockByProduct(
        unitsByProduct.keys.toList(),
      );
      _stockMovementService.ensureEnoughStock(
        currentStockByProduct: currentStockByProduct,
        requiredUnitsByProduct: unitsByProduct,
      );

      final batch = _firebaseService.firestore.batch();
      final saleRef = _firebaseService.firestore
          .collection(collectionNameSales)
          .doc();

      batch.set(saleRef, {
        'id': saleRef.id,
        'total': total,
        'date': FieldValue.serverTimestamp(),
        'items_count': items.length,
        'description': items
            .map((e) => '${e.quantity}x ${e.product.name}')
            .join(', '),
      });

      for (final item in items) {
        final detailRef = saleRef.collection(collectionNameSalesDetail).doc();
        final productRef = _firebaseService.firestore
            .collection(collectionNameProduct)
            .doc(item.product.id);

        batch.set(detailRef, {
          'id': detailRef.id,
          'product_id': item.product.id,
          'product_name': item.product.name,
          'quantity': item.quantity,
          'unit_type': item.unitType.value,
          'temperature': item.temperature.value,
          'subtotal': item.subtotal,
          'units_deducted': item.unitsToDeduct,
        });

        // En venta se resta stock físico.
        batch.update(productRef, {
          'stockUnits': FieldValue.increment(-item.unitsToDeduct),
        });
      }

      await batch.commit();
    } catch (e, stack) {
      debugPrint('[SalesFirestoreService] error al guardar venta: $e');
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Carga el stock actual por producto para validar disponibilidad de venta.
  Future<Map<String, int>> _loadCurrentStockByProduct(
    List<String> productIds,
  ) async {
    try {
      final snapshots = await Future.wait(
        productIds.map(
          (id) => _firebaseService.firestore
              .collection(collectionNameProduct)
              .doc(id)
              .get(),
        ),
      );

      final stockByProduct = <String, int>{};
      for (final snapshot in snapshots) {
        final data = snapshot.data();
        stockByProduct[snapshot.id] = (data?['stockUnits'] as int?) ?? 0;
      }
      return stockByProduct;
    } catch (e, stack) {
      debugPrint('[SalesFirestoreService] error al leer stock: $e');
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Obtiene las ventas del día actual ordenadas por fecha descendente.
  Stream<List<Map<String, dynamic>>> getSalesToday() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    return _firebaseService.firestore
        .collection(collectionNameSales)
        .where('date', isGreaterThanOrEqualTo: startOfDay)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Obtiene el detalle de una venta por id desde su subcolección.
  Future<List<Map<String, dynamic>>> getSaleDetails(String saleId) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameSales)
          .doc(saleId)
          .collection(collectionNameSalesDetail)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      debugPrint('[SalesFirestoreService] error al obtener detalle: $e');
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
