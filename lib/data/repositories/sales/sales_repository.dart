import 'package:punto_frio_donde_angel/core/core.dart';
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
    required UserSessionStorageService userSessionStorage,
  }) : _salesService = salesService,
       _userSessionStorage = userSessionStorage;

  final SalesFirestoreService _salesService;
  final UserSessionStorageService _userSessionStorage;

  /// Ventas ordenadas por fecha descendente como [SaleModel].
  ///
  /// [onDate] **null** = todas las ventas; un día = solo ese día calendario local.
  /// [startInclusive] / [endExclusive] = rango **[inicio, fin)** para filtros por periodo.
  Future<List<SaleModel>> getSales({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final raw = await _salesService.getSales(
      startInclusive: startInclusive,
      endExclusive: endExclusive,
      userId: _userSessionStorage.businessUserId,
    );
    return raw.map(SaleModel.fromFirestore).toList();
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

  /// Tramos de pago desde la subcolección `payment_splits` de la venta.
  ///
  /// Si no hay documentos (venta antigua), usar [fallbackFromParent] del [SaleModel] del listado.
  Future<List<PaymentSplit>> getSalePaymentSplits(String saleId) async {
    final raw = await _salesService.getSalePaymentSplits(saleId);
    return raw.map(PaymentSplit.fromMap).toList();
  }

  /// Confirma una venta: stock, documento, detalles y acreditación en una o dos cuentas.
  ///
  /// [paymentSplits] debe tener 1 o 2 elementos (la suma no tiene que coincidir con [total]).
  ///
  /// [saleRecordedAt] — día contable de la venta (y hora local actual en ese día); si es null,
  /// Firestore usa marca de servidor en `sales.date` (comportamiento legacy).
  ///
  /// Lanza: [ValidationFailure], [StockFailure] u otros [AppFailure] según el servicio.
  Future<void> saveSale(
    List<CartItemModel> items, {
    required int subtotalBeforeDiscount,
    required int discountAmount,
    required int total,
    required List<PaymentSplit> paymentSplits,
    DateTime? saleRecordedAt,
    String? shiftId,
  }) async {
    try {
      await _salesService.saveSale(
        SaveSaleParams(
          items: items,
          subtotalBeforeDiscount: subtotalBeforeDiscount,
          discountAmount: discountAmount,
          total: total,
          userId: _userSessionStorage.businessUserId,
          userName: _userSessionStorage.userName,
          paymentSplits: paymentSplits,
          saleRecordedAt: saleRecordedAt,
          shiftId: shiftId,
        ),
      );
    } catch (e) {
      rethrow;
    }
  }
}
