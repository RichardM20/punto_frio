/// Parámetros para registrar decisión de reinversión (sin débito en cuenta).
class RecordOwnerProfitReinvestParams {
  const RecordOwnerProfitReinvestParams({
    required this.userId,
    required this.calendarMonthKey,
    required this.performedByName,
    required this.suggestedAmountCop,
    this.note,
  });

  final String userId;
  final String calendarMonthKey;
  final String performedByName;
  final int suggestedAmountCop;
  final String? note;
}
