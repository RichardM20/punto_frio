import '../models/models.dart';
import '../services/services.dart';

/// Repositorio para registrar compras (surtido) de inventario.
class PurchaseRepository {
  final PurchaseFirestoreService _purchaseService;
  final String userId;
  final String userName;

  /// Crea el repositorio con su servicio de persistencia.
  PurchaseRepository({
    required PurchaseFirestoreService purchaseService,
    required this.userId,
    required this.userName,
  }) : _purchaseService = purchaseService;

  /// Guarda una compra y delega la adición de stock en unidades.
  ///
  /// Cada ítem ya debe traer su conversión a unidades físicas para actualizar
  /// `stockUnits` de manera consistente en Firestore.
  Future<void> savePurchase(List<CartItemModel> items) async {
    try {
      await _purchaseService.registerPurchase(
        items: items,
        userId: userId,
        userName: userName,
      );
    } catch (e) {
      rethrow;
    }
  }
}
