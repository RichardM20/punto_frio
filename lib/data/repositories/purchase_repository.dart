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
  /// Construye [RegisterPurchaseParams] con [userId]/[userName] del repositorio y el resto desde la UI.
  ///
  /// Parámetros:
  /// [items] - Líneas con `cost` (COP por línea) y unidades a sumar al stock.
  /// [paymentMethod] - Código de medio de pago (coherente con [AccountType]).
  /// [paymentMethodLabel] - Etiqueta legible del método (se persiste en `payment_method_label`).
  /// [financialAccountId] - Cuenta de la que sale el dinero (**obligatorio**, id Firestore).
  /// [financialAccountLabel] - Etiqueta visible de la cuenta (`financial_account_name` en Firestore).
  ///
  /// Retorna: [Future<void>] al confirmar transacción.
  ///
  /// Lanza: [ValidationFailure] si saldo insuficiente o cuenta inválida; otros [AppFailure] del servicio.
  Future<void> savePurchase(
    List<CartItemModel> items, {
    required String paymentMethod,
    required String paymentMethodLabel,
    required String financialAccountId,
    required String financialAccountLabel,
  }) async {
    try {
      await _purchaseService.registerPurchase(
        RegisterPurchaseParams(
          items: items,
          userId: userId,
          userName: userName,
          paymentMethod: paymentMethod,
          paymentMethodLabel: paymentMethodLabel,
          financialAccountId: financialAccountId,
          financialAccountLabel: financialAccountLabel,
        ),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Compras ordenadas por fecha descendente como [PurchaseModel].
  ///
  /// Retorna: Lista mapeada con [PurchaseModel.fromFirestore] (cada mapa incluye `id`).
  ///
  /// Lanza: Repropaga errores del servicio ([AppFailure]).
  Future<List<PurchaseModel>> getPurchases({DateTime? onDate}) async {
    final raw = await _purchaseService.getPurchases(onDate: onDate);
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
  Future<List<PurchaseDetailModel>> getPurchaseDetails(String purchaseId) async {
    final response = await _purchaseService.getPurchaseDetails(purchaseId);
    return response.map(PurchaseDetailModel.fromFirestore).toList();
  }
}
