import '../models/models.dart';
import '../services/services.dart';

/// Caso de uso de registro de compras (surtido) con contexto de usuario.
class PurchaseRepository {
  /// Parámetros:
  /// [purchaseService] - Escritura transaccional compra + stock + saldo.
  /// [userId] / [userName] - Auditoría en el documento de compra.
  PurchaseRepository({
    required PurchaseFirestoreService purchaseService,
    required this.userId,
    required this.userName,
  }) : _purchaseService = purchaseService;

  final PurchaseFirestoreService _purchaseService;
  final String userId;
  final String userName;

  /// Persiste compra completa delegando en [PurchaseFirestoreService.registerPurchase].
  ///
  /// [paymentSplits]: 1 o 2 tramos; suma de montos = costo total del carrito; saldo validado por cuenta.
  /// [applyWeightedRetailPrices]: si es `false`, el promedio ponderado no reescribe `prices` (solo `costPerBoxCOP` cuando cambia).
  ///
  /// Retorna [RegisterPurchaseResult] (precios recalculados y/o solo costo por caja).
  ///
  /// Lanza: [ValidationFailure] si saldo insuficiente o cuenta inválida; otros [AppFailure] del servicio.
  Future<RegisterPurchaseResult> savePurchase(
    List<CartItemModel> items, {
    required List<PaymentSplit> paymentSplits,
    bool applyWeightedRetailPrices = true,
  }) async {
    return _purchaseService.registerPurchase(
      RegisterPurchaseParams(
        items: items,
        userId: userId,
        userName: userName,
        paymentSplits: paymentSplits,
        applyWeightedRetailPrices: applyWeightedRetailPrices,
      ),
    );
  }

  /// Compras ordenadas por fecha descendente como [PurchaseModel].
  ///
  /// Retorna: Lista mapeada con [PurchaseModel.fromFirestore] (cada mapa incluye `id`).
  ///
  /// Lanza: Repropaga errores del servicio ([AppFailure]).
  Future<List<PurchaseModel>> getPurchases({DateTime? onDate}) async {
    final raw = await _purchaseService.getPurchases(
      onDate: onDate,
      userId: userId,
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
