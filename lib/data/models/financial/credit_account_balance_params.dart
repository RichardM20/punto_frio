/// Parámetros para acreditar saldo en una cuenta operativa sin debitar otra
/// (`account_balance_credits` + `increment` en `financial_accounts`).
///
/// El servicio valida cuenta activa, propiedad, monto, [performedByName] y [note]
/// tras `trim` (límites de longitud en la capa de servicio).
class CreditAccountBalanceParams {
  /// Crea el DTO para un ingreso atómico a una cuenta.
  ///
  /// Parámetros:
  /// [accountId] - Id del documento en `financial_accounts`.
  /// [amountCop] - COP enteros; debe ser `> 0`.
  /// [userId] - Dueño de la cuenta (`user_id` en Firestore).
  /// [performedByName] - Quien declara el movimiento.
  /// [note] - Motivo obligatorio (no vacío tras trim en servicio).
  const CreditAccountBalanceParams({
    required this.accountId,
    required this.amountCop,
    required this.userId,
    required this.performedByName,
    required this.note,
    this.shiftId,
  });

  final String accountId;
  final int amountCop;
  final String userId;
  final String performedByName;
  final String note;

  /// Turno de caja abierto al registrar el ingreso.
  final String? shiftId;
}
