import 'cart_product_model.dart';

/// Agregación de datos para registrar una compra/surtido en una sola llamada al servicio.
///
/// Evita listas largas de parámetros en [PurchaseFirestoreService.registerPurchase] y
/// documenta el contrato de entrada (carrito, auditoría y pago).
class RegisterPurchaseParams {
  /// Crea el DTO con todos los campos requeridos por la persistencia transaccional.
  ///
  /// Parámetros:
  /// [items] - Líneas del carrito con `cost` y unidades de stock.
  /// [userId] / [userName] - Usuario que registra la compra.
  /// [paymentMethod] - Código persistido en Firestore (p. ej. `cash`, `bank`).
  /// [paymentMethodLabel] - Texto legible del medio de pago (p. ej. "Efectivo"); se guarda en `payment_method_label`.
  /// [financialAccountId] - Id del documento en `financial_accounts`.
  /// [financialAccountLabel] - Etiqueta visible de la cuenta (p. ej. nombre en UI); se guarda en `financial_account_name`.
  const RegisterPurchaseParams({
    required this.items,
    required this.userId,
    required this.userName,
    required this.paymentMethod,
    required this.paymentMethodLabel,
    required this.financialAccountId,
    required this.financialAccountLabel,
  });

  final List<CartItemModel> items;
  final String userId;
  final String userName;
  final String paymentMethod;
  final String paymentMethodLabel;
  final String financialAccountId;
  final String financialAccountLabel;
}
