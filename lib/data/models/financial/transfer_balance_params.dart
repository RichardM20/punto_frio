/// Parámetros para mover saldo entre cuentas operativas (`financial_accounts`)
/// sin venta ni compra.
///
/// El servicio valida montos, cuentas activas y que [performedByName] no quede
/// vacío tras `trim` (límite máximo de longitud en la capa de servicio).
class TransferBalanceParams {
  /// Crea el DTO para una transferencia atómica origen → destino.
  ///
  /// Parámetros:
  /// [fromAccountId] / [toAccountId] - Ids de documentos en `financial_accounts`.
  /// [amountCop] - COP enteros; debe ser `> 0` y no superar el saldo del origen (validación en servicio).
  /// [userId] - Dueño de las cuentas (`user_id` en Firestore).
  /// [performedByName] - Nombre de quien declara el movimiento en el momento del registro
  /// (dato operativo; distinto del id técnico de Auth).
  const TransferBalanceParams({
    required this.fromAccountId,
    required this.toAccountId,
    required this.amountCop,
    required this.userId,
    required this.performedByName,
    this.note,
    this.shiftId,
  });

  final String fromAccountId;
  final String toAccountId;
  final int amountCop;
  final String userId;
  final String performedByName;

  /// Contexto opcional persistido en el documento de la transferencia.
  final String? note;

  /// Turno de caja abierto al registrar la transferencia.
  final String? shiftId;
}
