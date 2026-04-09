import 'cart_product_model.dart';

/// Agregación de datos para persistir una venta en una sola llamada a [SalesFirestoreService.saveSale].
///
/// Agrupa carrito, montos (subtotal, descuento, total), auditoría de usuario y datos de
/// cobro/cuenta para evitar firmas largas y documentar el contrato de entrada.
class SaveSaleParams {
  /// Crea el DTO con todos los campos que la transacción de venta requiere.
  ///
  /// Parámetros:
  /// [items] - Líneas del carrito con `unitsToDeduct` por presentación.
  /// [subtotalBeforeDiscount] - Suma de subtotales de línea antes del descuento (COP).
  /// [discountAmount] - Descuento global de la venta (COP).
  /// [total] - Total cobrado (COP); debe alinearse con subtotal − descuento; se acredita en cuenta.
  /// [userId] / [userName] - Quién registra la venta.
  /// [paymentMethod] - Código persistido (p. ej. `cash`, `bank`).
  /// [paymentMethodLabel] - Etiqueta legible para historial.
  /// [financialAccountId] - Id del documento en `financial_accounts`.
  /// [financialAccountName] - Nombre denormalizado.
  const SaveSaleParams({
    required this.items,
    required this.subtotalBeforeDiscount,
    required this.discountAmount,
    required this.total,
    required this.userId,
    required this.userName,
    required this.paymentMethod,
    required this.paymentMethodLabel,
    required this.financialAccountId,
    required this.financialAccountName,
  });

  final List<CartItemModel> items;
  final int subtotalBeforeDiscount;
  final int discountAmount;
  final int total;
  final String userId;
  final String userName;
  final String paymentMethod;
  final String paymentMethodLabel;
  final String financialAccountId;
  final String financialAccountName;
}
