/// Resultado al confirmar el bottom sheet «Agregar Presentación».
class SalePresentationDraft {
  const SalePresentationDraft({
    required this.nombre,
    required this.conversionFactor,
    this.barcode,
    this.precioFrioCop = 0,
    this.precioClimaCop = 0,
    this.priceIsManualSingle = false,
    this.priceIsManualCold = false,
    this.priceIsManualAmbient = false,
  });

  final String nombre;
  final int conversionFactor;

  /// Código de barras opcional de esta presentación.
  final String? barcode;

  final int precioFrioCop;
  final int precioClimaCop;
  final bool priceIsManualSingle;
  final bool priceIsManualCold;
  final bool priceIsManualAmbient;
}
