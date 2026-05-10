import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Modelo de detalle por producto dentro de una compra (surtido).
///
/// Los documentos viven en la subcolección de detalle bajo cada compra; los campos
/// coinciden con la escritura en [PurchaseFirestoreService.registerPurchase]
/// (`units_added`, `total_cost`, presentación, temperatura).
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
    );
  }

  /// Presentación legible: Unidad, Sixpack o Caja ([UnitType.label]).
  String get presentationLabel => UnitType.fromString(unitType).label;

  /// Temperatura legible vía [Temperature] (mismo criterio que [SaleDetailModel]).
  String get temperatureDisplayLabel =>
      Temperature.fromString(temperature).label;

  /// Texto para listados de historial: presentación, temperatura y dos niveles de cantidad.
  String get historyDetailMetaLine =>
      'Cantidad vendida: $quantity $presentationLabel · '
      'Temperatura: $temperatureDisplayLabel';
}
