import 'package:punto_frio_donde_angel/data/data.dart';

/// Repositorio para consultar ventas y sus detalles históricos.
class SalesRepository {
  final SalesFirestoreService _salesService;
  final String userId;
  final String userName;

  /// Crea el repositorio con su servicio de Firestore.
  SalesRepository({
    required SalesFirestoreService salesService,
    required this.userId,
    required this.userName,
  }) : _salesService = salesService;

  /// Obtiene las ventas del día y las mapea a `SaleModel`.
  Stream<List<SaleModel>> getSalesToday() {
    return _salesService.getSalesToday().map((snapshotList) {
      return snapshotList.map((json) {
        return SaleModel.fromFirestore(json);
      }).toList();
    });
  }

  /// Obtiene y mapea el detalle de una venta por su id.
  Future<List<SaleDetailModel>> getSaleDetails(String saleId) async {
    try {
      final response = await _salesService.getSaleDetails(saleId);
      return response.map((e) {
        return SaleDetailModel.fromFirestore(e);
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Persiste la venta y delega la deducción de stock por unidades.
  ///
  /// El cálculo de unidades a descontar viene precalculado en cada item del
  /// carrito (`unitsToDeduct`) y se aplica en el servicio con escritura atómica.
  Future<void> saveSale(List<CartItemModel> items, int total) async {
    try {
      await _salesService.saveSale(
        items: items,
        total: total,
        userId: userId,
        userName: userName,
      );
    } catch (e) {
      rethrow;
    }
  }
}
