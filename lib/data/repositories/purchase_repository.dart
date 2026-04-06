import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Repositorio para registrar compras (surtido) de inventario.
class PurchaseRepository {
  final PurchaseFirestoreService _purchaseService;

  /// Crea el repositorio con su servicio de persistencia.
  PurchaseRepository({required PurchaseFirestoreService purchaseService})
    : _purchaseService = purchaseService;

  /// Guarda una compra y delega la adición de stock en unidades.
  ///
  /// Cada ítem ya debe traer su conversión a unidades físicas para actualizar
  /// `stockUnits` de manera consistente en Firestore.
  Future<void> savePurchase(List<CartItemModel> items) async {
    try {
      await _purchaseService.registerPurchase(items);
    } catch (e) {
      debugPrint('[PurchaseRepository] Registrar una compra error: $e');
      rethrow;
    }
  }
}
