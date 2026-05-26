import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Modelo de detalle por producto dentro de una compra (surtido).
///
/// Los documentos viven en la subcolección de detalle bajo cada compra; los campos
/// coinciden con la escritura en [PurchaseFirestoreService.registerPurchase]
/// (`units_added`, `total_cost`, presentación, temperatura).
///
/// Soporta tanto líneas legacy (`unit_type` = `unit`/`sixpack`/`box`) como
/// configurables (`unit_type` = `sale_presentation` + `presentation_name`).
class PurchaseDetailModel {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final int totalCost;
  final String temperature;
  final String unitType;

  /// Unidades individuales sumadas a `stockUnits` según la presentación comprada.
  final int unitsAdded;

  /// Nombre legible de la presentación configurable (ej: "Litro", "250 gramos").
  /// Solo presente cuando `unitType == 'sale_presentation'`.
  final String? presentationName;

  /// Crea un detalle de compra con trazabilidad de stock.
  PurchaseDetailModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.totalCost,
    required this.temperature,
    required this.unitType,
    required this.unitsAdded,
    this.presentationName,
  });

  /// Construye un detalle desde un mapa de Firestore (misma forma que [SaleDetailModel] en ventas).
  factory PurchaseDetailModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    return PurchaseDetailModel(
      id: data['id'] as String? ?? '',
      productId: data['product_id'] as String? ?? '',
      productName: data['product_name'] as String? ?? '',
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      totalCost: (data['total_cost'] as num?)?.toInt() ?? 0,
      temperature: data['temperature'] as String? ?? '',
      unitType: data['unit_type'] as String? ?? '',
      unitsAdded: (data['units_added'] as num?)?.toInt() ?? 0,
      presentationName: data['presentation_name'] as String?,
    );
  }

  bool get _isConfigurable => unitType == 'sale_presentation';

  /// Presentación legible: nombre configurable o legacy (Unidad/Sixpack/Caja).
  String get presentationLabel =>
      _isConfigurable && presentationName != null && presentationName!.isNotEmpty
          ? presentationName!
          : UnitType.fromString(unitType).label;

  /// Temperatura legible vía [Temperature] (mismo criterio que [SaleDetailModel]).
  String get temperatureDisplayLabel =>
      Temperature.fromString(temperature).label;

  /// Texto para listados de historial: presentación y cantidad.
  String get historyDetailMetaLine {
    final parts = <String>['Cantidad: $quantity $presentationLabel'];
    if (!_isConfigurable && temperature.isNotEmpty) {
      parts.add('Temperatura: $temperatureDisplayLabel');
    }
    return parts.join(' · ');
  }
}
