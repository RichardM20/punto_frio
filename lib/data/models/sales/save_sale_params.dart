import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Agregación de datos para persistir una venta en una sola llamada a [SalesFirestoreService.saveSale].
///
/// Agrupa carrito, montos (subtotal, descuento, total), auditoría de usuario y
/// **uno o dos** tramos de cobro en [paymentSplits] (pago simple o mixto efectivo+banco).
class SaveSaleParams {
  /// Crea el DTO con todos los campos que la transacción de venta requiere.
  ///
  /// Parámetros:
  /// [items] - Líneas del carrito con `unitsToDeduct` por presentación.
  /// [subtotalBeforeDiscount] - Suma de subtotales de línea antes del descuento (COP).
  /// [discountAmount] - Descuento global de la venta (COP).
  /// [total] - Total cobrado (COP); debe coincidir con la suma de [paymentSplits].
  /// [userId] / [userName] - Quién registra la venta.
  /// [paymentSplits] - 1 o 2 tramos; con 2, obligatorio efectivo + banco y cuentas distintas.
  /// [saleRecordedAt] - Si no es null, se guarda en `sales.date` (p. ej. liquidación de fiado = fecha de creación de la deuda).
  const SaveSaleParams({
    required this.items,
    required this.subtotalBeforeDiscount,
    required this.discountAmount,
    required this.total,
    required this.userId,
    required this.userName,
    required this.paymentSplits,
    this.saleRecordedAt,
    this.shiftId,
    this.totalCostCop,
  });

  final List<CartItemModel> items;
  final int subtotalBeforeDiscount;
  final int discountAmount;
  final int total;
  final String userId;
  final String userName;

  /// Tramos de pago (1 simple, 2 mixto); validados en el servicio Firestore.
  final List<PaymentSplit> paymentSplits;

  /// Fecha de la venta en histórico; si es null se usa hora del servidor al persistir.
  final DateTime? saleRecordedAt;

  /// Turno de caja abierto al registrar la venta (`cash_shifts` id).
  final String? shiftId;

  /// CMV congelado (p. ej. liquidación de fiado desde `debts.total_cost_cop`).
  /// Si es null, se calcula desde [items] al persistir.
  final int? totalCostCop;
}
