import 'cart_product_model.dart';
import 'payment_split.dart';

/// Agregación de datos para registrar una compra/surtido en una sola llamada al servicio.
///
/// Evita listas largas de parámetros en [PurchaseFirestoreService.registerPurchase] y
/// documenta el contrato de entrada (carrito, auditoría y pago en uno o dos tramos).
class RegisterPurchaseParams {
  /// Crea el DTO con todos los campos requeridos por la persistencia transaccional.
  ///
  /// Parámetros:
  /// [items] - Líneas del carrito con `cost` y unidades de stock.
  /// [userId] / [userName] - Usuario que registra la compra.
  /// [paymentSplits] - 1 o 2 tramos; suma de `amountCop` debe ser el costo total del carrito.
  const RegisterPurchaseParams({
    required this.items,
    required this.userId,
    required this.userName,
    required this.paymentSplits,
  });

  final List<CartItemModel> items;
  final String userId;
  final String userName;

  /// Tramos desde los que se debita el costo; saldo validado por cuenta en el servicio.
  final List<PaymentSplit> paymentSplits;
}
