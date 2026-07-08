import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Caso de uso de registro de compras (surtido) con contexto de usuario.
class PurchaseRepository {
  /// Parámetros:
  /// [purchaseService] - Escritura transaccional compra + stock + saldo.
  /// [userId] / [userName] - Auditoría en el documento de compra.
  PurchaseRepository({
    required PurchaseFirestoreService purchaseService,
    required UserSessionStorageService userSessionStorage,
  }) : _purchaseService = purchaseService,
       _userSessionStorage = userSessionStorage;
  final UserSessionStorageService _userSessionStorage;
  final PurchaseFirestoreService _purchaseService;

  /// Persiste compra completa delegando en [PurchaseFirestoreService.registerPurchase].
  ///
  /// [paymentSplits]: 1 o 2 tramos; suma de montos = costo total del carrito; saldo validado por cuenta.
  /// [applyWeightedRetailPricesByProductId]: por `productId`, `false` evita reescribir `prices` en ese producto.
  ///
  /// Retorna [RegisterPurchaseResult] (precios recalculados y/o solo costo por caja).
  ///
  /// Lanza: [ValidationFailure] si saldo insuficiente o cuenta inválida; otros [AppFailure] del servicio.
  Future<RegisterPurchaseResult> savePurchase(
    List<CartItemModel> items, {
    required List<PaymentSplit> paymentSplits,
    required String supplierId,
    required String supplierName,
    Map<String, bool> applyWeightedRetailPricesByProductId = const {},
    String? shiftId,
  }) async {
    final params = RegisterPurchaseParams(
      items: items,
      paymentSplits: paymentSplits,
      supplierId: supplierId,
      supplierName: supplierName,
      applyWeightedRetailPricesByProductId: applyWeightedRetailPricesByProductId,
      shiftId: shiftId,
    );
    return _purchaseService.registerPurchase(
      params,
      userId: _userSessionStorage.businessUserId,
      userName: _userSessionStorage.userName,
    );
  }

  /// Compras ordenadas por fecha descendente como [PurchaseModel].
  ///
  /// Retorna: Lista mapeada con [PurchaseModel.fromFirestore] (cada mapa incluye `id`).
  ///
  /// Lanza: Repropaga errores del servicio ([AppFailure]).
  Future<List<PurchaseModel>> getPurchases({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final raw = await _purchaseService.getPurchases(
      startInclusive: startInclusive,
      endExclusive: endExclusive,
      userId: _userSessionStorage.businessUserId,
    );
    return raw.map(PurchaseModel.fromFirestore).toList();
  }

  /// Líneas de detalle de una compra como modelos tipados.
  ///
  /// Parámetros:
  /// [purchaseId] - Id del documento de compra.
  ///
  /// Retorna: Lista de [PurchaseDetailModel].
  ///
  /// Lanza: Repropaga errores del servicio ([AppFailure]).
  Future<List<PurchaseDetailModel>> getPurchaseDetails(
    String purchaseId,
  ) async {
    final response = await _purchaseService.getPurchaseDetails(purchaseId);
    return response.map(PurchaseDetailModel.fromFirestore).toList();
  }

  /// Tramos de pago en subcolección `payment_splits` bajo la compra.
  ///
  /// Lista vacía en servicio → se usa [fallbackFromParent] (cabecera del historial).
  Future<List<PaymentSplit>> getPurchasePaymentSplits(String purchaseId) async {
    final raw = await _purchaseService.getPurchasePaymentSplits(purchaseId);
    return raw.map(PaymentSplit.fromMap).toList();
  }
}
