import 'package:punto_frio_donde_angel/data/models/models.dart'
    show SalePresentationDraft;

/// Parámetros para abrir el sheet desde el formulario de producto.
class AddPresentationSheetParams {
  const AddPresentationSheetParams({
    required this.showPrecioFrio,
    required this.showPrecioClima,
    this.costPerBaseUnitCop = 0,
    this.baseUnitType = 'unidad',
    this.onConfirm,
  });

  final bool showPrecioFrio;
  final bool showPrecioClima;
  final int costPerBaseUnitCop;
  final String baseUnitType;
  final void Function(SalePresentationDraft draft)? onConfirm;

  bool get showPrecioUnico => !showPrecioFrio && !showPrecioClima;
}
