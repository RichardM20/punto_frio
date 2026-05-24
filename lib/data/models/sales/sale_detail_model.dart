import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Modelo de detalle por producto dentro de una venta.
class SaleDetailModel {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final int subtotal;
  final String temperature;
  final String unitType;
  final int unitsDeducted;

  /// Presentación configurable (`presentation_name` en Firestore).
  final String? presentationName;

  /// Id embebido en `sale_presentations` del producto.
  final String? salePresentationId;

  /// Categoría del producto al momento de la venta (snapshot; puede faltar en docs viejos).
  final String? categoryId;

  /// Crea un detalle de venta con trazabilidad de stock.
  SaleDetailModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.subtotal,
    required this.temperature,
    required this.unitType,
    required this.unitsDeducted,
    this.presentationName,
    this.salePresentationId,
    this.categoryId,
  });

  /// Construye un detalle de venta desde un mapa de Firestore.
  ///
  /// `unitsDeducted` representa unidades individuales descontadas de
  /// `stockUnits`, ya convertidas desde la presentación vendida.
  factory SaleDetailModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    return SaleDetailModel(
      id: data['id'] as String? ?? '',
      productId: data['product_id'] as String? ?? '',
      productName: data['product_name'] as String? ?? '',
      quantity: (data['quantity'] as num?)?.toInt() ?? 0,
      subtotal: (data['subtotal'] as num?)?.toInt() ?? 0,
      temperature: data['temperature'] as String? ?? '',
      unitType: data['unit_type'] as String? ?? '',
      unitsDeducted: (data['units_deducted'] as num?)?.toInt() ?? 0,
      presentationName: data['presentation_name'] as String?,
      salePresentationId: data['sale_presentation_id'] as String?,
      categoryId: data['category_id'] as String?,
    );
  }

  /// Presentación legible: nombre configurable o [UnitType.label].
  String get presentationLabel {
    final name = presentationName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (unitType == 'sale_presentation') return 'Presentación';
    return UnitType.fromString(unitType).label;
  }

  /// Temperatura legible: Fría o Caliente (sin depender del texto crudo en Firestore).
  String get temperatureDisplayLabel {
    return Temperature.fromString(temperature).label;
  }

  /// Texto para listados de historial: presentación, temperatura y dos niveles de cantidad.
  String get historyDetailMetaLine {
    final pres = presentationLabel;
    final temp = temperatureDisplayLabel;
    if (unitType == 'sale_presentation') {
      return 'Cantidad: $quantity · $pres · $temp · '
          '$unitsDeducted u. inventario';
    }
    return 'Cantidad vendida: $quantity $pres · Temperatura: $temp';
  }
}
