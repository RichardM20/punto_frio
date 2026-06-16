/// Parámetros para abrir un turno en [collectionNameCashShifts].
class OpenCashShiftParams {
  const OpenCashShiftParams({
    required this.userId,
    required this.openedBy,
    required this.openedByName,
    required this.mainAccountId,
    required this.openingBalances,
  });

  final String userId;
  final String openedBy;
  final String openedByName;
  final String mainAccountId;

  /// Saldos de apertura por cuenta (`account_id` → COP).
  final Map<String, int> openingBalances;
}
