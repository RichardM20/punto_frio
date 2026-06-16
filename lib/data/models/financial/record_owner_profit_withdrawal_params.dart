/// Parámetros para registrar un retiro de ganancia del dueño (Recaudar).
class RecordOwnerProfitWithdrawalParams {
  const RecordOwnerProfitWithdrawalParams({
    required this.userId,
    required this.calendarMonthKey,
    required this.accountId,
    required this.amountCop,
    required this.performedByName,
    required this.suggestedAmountCop,
    this.note,
    this.shiftId,
  });

  final String userId;
  final String calendarMonthKey;
  final String accountId;
  final int amountCop;
  final String performedByName;

  /// Ganancia dueño sugerida del mes (auditoría).
  final int suggestedAmountCop;
  final String? note;

  /// Turno de caja abierto al registrar el retiro.
  final String? shiftId;
}
