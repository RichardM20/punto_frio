import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Casos de uso de ventas: historial del día, detalle y confirmación de venta.
///
/// No accede a Firestore directamente; delega en [SalesFirestoreService].
class SalesRepository {
  /// Parámetros:
  /// [salesService] - Persistencia y consultas.
  /// [userId] / [userName] - Inyectados para auditoría en `saveSale`.
  SalesRepository({
    required SalesFirestoreService salesService,
    required this.userId,
    required this.userName,
  }) : _salesService = salesService;

  final SalesFirestoreService _salesService;
  final String userId;
  final String userName;

  /// Ventas del día calendario actual como [SaleModel].
  ///
  /// Retorna: [Stream] alineado con [SalesFirestoreService.getSalesToday], mapeando cada
  /// mapa (incluye `id`) mediante [SaleModel.fromFirestore].
  Stream<List<SaleModel>> getSalesToday() {
    return _salesService.getSalesToday().map((snapshotList) {
      return snapshotList.map((json) {
        return SaleModel.fromFirestore(json);
      }).toList();
    });
  }

  /// Líneas de detalle de una venta como modelos tipados.
  ///
  /// Parámetros:
  /// [saleId] - Id del documento de venta.
  ///
  /// Retorna: Lista de [SaleDetailModel].
  ///
  /// Lanza: Repropaga errores del servicio ([AppFailure]).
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

  /// Confirma una venta: stock, documento, detalles y acreditación en cuenta (transacción única en servicio).
  ///
  /// Construye [SaveSaleParams] con [userId]/[userName] del repositorio y el resto desde el controller.
  ///
  /// Parámetros:
  /// [items] - Carrito con `unitsToDeduct` por línea.
  /// [subtotalBeforeDiscount] - Suma de subtotales antes del descuento (COP).
  /// [discountAmount] - Descuento aplicado (COP).
  /// [total] - Total cobrado; se incrementa en `current_balance` de la cuenta.
  /// [paymentMethod] / [paymentMethodLabel] - Trazabilidad de medio de pago.
  /// [financialAccountId] / [financialAccountName] - Cuenta que recibe el ingreso.
  ///
  /// Retorna: [Future<void>] al completar [SalesFirestoreService.saveSale].
  ///
  /// Lanza: [ValidationFailure], [StockFailure] u otros [AppFailure] según el servicio.
  Future<void> saveSale(
    List<CartItemModel> items, {
    required int subtotalBeforeDiscount,
    required int discountAmount,
    required int total,
    required String paymentMethod,
    required String paymentMethodLabel,
    required String financialAccountId,
    required String financialAccountName,
  }) async {
    try {
      await _salesService.saveSale(
        SaveSaleParams(
          items: items,
          subtotalBeforeDiscount: subtotalBeforeDiscount,
          discountAmount: discountAmount,
          total: total,
          userId: userId,
          userName: userName,
          paymentMethod: paymentMethod,
          paymentMethodLabel: paymentMethodLabel,
          financialAccountId: financialAccountId,
          financialAccountName: financialAccountName,
        ),
      );
    } catch (e) {
      rethrow;
    }
  }
}
