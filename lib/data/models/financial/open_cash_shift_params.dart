/// Parámetros para abrir un turno en [collectionNameCashShifts].
class OpenCashShiftParams {
  const OpenCashShiftParams({
    required this.userId,
    required this.openedBy,
    required this.openedByName,
    required this.mainAccountId,
    this.openingBalances = const {},
    this.operatingOpenings = const {},
    this.bankOperatingAccountId,
    this.bankOpeningBalanceCop,
  });

  final String userId;
  final String openedBy;
  final String openedByName;
  final String mainAccountId;

  /// Legacy: snapshot por cada cuenta efectivo sin transferencia.
  final Map<String, int> openingBalances;

  /// Fondos a transferir desde caja mayor → cajas menores (nuevo modelo).
  final Map<String, int> operatingOpenings;

  /// Cuenta bancaria única del turno (opcional si el negocio no tiene bancos).
  final String? bankOperatingAccountId;

  /// Saldo de apertura según app bancaria (snapshot de conciliación).
  final int? bankOpeningBalanceCop;

  bool get usesOperatingModel => operatingOpenings.isNotEmpty;
}
