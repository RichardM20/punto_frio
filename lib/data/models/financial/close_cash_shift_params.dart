/// Parámetros para cerrar un turno abierto en [collectionNameCashShifts].
class CloseCashShiftParams {
  const CloseCashShiftParams({
    required this.userId,
    required this.shiftId,
    required this.closedBy,
    required this.closedByName,
    required this.countedClosing,
    required this.expectedClosing,
    this.notes,
    this.bankExpectedClosingCop,
    this.bankClosingBalanceCop,
    this.bankVarianceCop,
  });

  final String userId;
  final String shiftId;
  final String closedBy;
  final String closedByName;

  /// Efectivo contado por cuenta (`account_id` → COP).
  final Map<String, int> countedClosing;

  /// Saldo esperado por cuenta al cierre (calculado antes de la transacción).
  final Map<String, int> expectedClosing;

  /// Obligatoria si hay diferencia entre contado y esperado.
  final String? notes;

  /// Conciliación bancaria al cierre (modelo caja mayor/menor).
  final int? bankExpectedClosingCop;
  final int? bankClosingBalanceCop;
  final int? bankVarianceCop;
}
