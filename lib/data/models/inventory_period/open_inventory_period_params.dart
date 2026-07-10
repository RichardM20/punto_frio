/// Parámetros para abrir un periodo de arqueo de inventario.
class OpenInventoryPeriodParams {
  const OpenInventoryPeriodParams({
    required this.userId,
    required this.openedByName,
    required this.openingUnitsByProductId,
    this.previousPeriodId,
  });

  final String userId;
  final String openedByName;

  /// `productId` → unidades base al abrir el periodo.
  final Map<String, int> openingUnitsByProductId;

  final String? previousPeriodId;
}
