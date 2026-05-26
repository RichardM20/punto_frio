import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Línea de producto fiado bajo un documento de [collectionNameDebts].
class DebtLineModel {
  /// Crea la línea con datos de lectura o de creación.
  DebtLineModel({
    required this.id,
    required this.productId,
    required this.productNameSnapshot,
    required this.unitType,
    required this.temperature,
    required this.quantity,
    required this.unitsDiscounted,
    required this.unitPriceCop,
    required this.lineTotalCop,
    required this.sortOrder,
    this.salePresentationId,
    this.presentationName,
    this.presentationConversionFactor,
  });

  final String id;
  final String productId;
  final String productNameSnapshot;

  /// Valor crudo: `sale_presentation` o legacy `unit` / `sixpack` / `box`.
  final String unitType;
  final Temperature temperature;
  final int quantity;
  final int unitsDiscounted;
  final int unitPriceCop;
  final int lineTotalCop;
  final int sortOrder;
  final String? salePresentationId;
  final String? presentationName;
  final int? presentationConversionFactor;

  /// Línea creada con flujo configurable.
  bool get isConfigurableLine =>
      unitType == 'sale_presentation' ||
      (salePresentationId != null && salePresentationId!.isNotEmpty);

  /// Presentación legible (configurable o legacy).
  String get presentationLabel {
    final name = presentationName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (unitType == 'sale_presentation') return 'Presentación';
    return UnitType.fromString(unitType).label;
  }

  /// Solo lectura de fiados antiguos (sin `sale_presentation`).
  UnitType? get legacyUnitType =>
      isConfigurableLine ? null : UnitType.fromString(unitType);

  /// Parse desde subcolección `lines`.
  factory DebtLineModel.fromMap(Map<String, dynamic> m) {
    return DebtLineModel(
      id: (m['id'] as String?) ?? '',
      productId: (m['product_id'] as String?) ?? '',
      productNameSnapshot: (m['product_name_snapshot'] as String?) ?? '',
      unitType: m['unit_type'] as String? ?? 'unit',
      temperature: Temperature.fromString(m['temperature'] as String? ?? ''),
      quantity: (m['quantity'] as num?)?.toInt() ?? 0,
      unitsDiscounted: (m['units_discounted'] as num?)?.toInt() ?? 0,
      unitPriceCop: (m['unit_price_cop'] as num?)?.toInt() ?? 0,
      lineTotalCop: (m['line_total_cop'] as num?)?.toInt() ?? 0,
      sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
      salePresentationId: m['sale_presentation_id'] as String?,
      presentationName: m['presentation_name'] as String?,
      presentationConversionFactor:
          (m['presentation_conversion_factor'] as num?)?.toInt(),
    );
  }
}

/// Construye [CartItemModel] para venta ledger al liquidar fiado.
///
/// Both configurable and legacy debt lines produce a cart item with
/// `unitPriceCop` and `presentationConversionFactor` so that
/// `cartLineSubtotalCop` / `cartLineUnitsToDeduct` work uniformly.
CartItemModel cartItemFromDebtLine(DebtLineModel line) {
  final product = ProductModel(
    id: line.productId,
    name: line.productNameSnapshot,
    stockUnits: 0,
    minimumThreshold: 0,
    prices: const {},
  );

  if (line.isConfigurableLine) {
    return CartItemModel(
      product: product,
      unitType: UnitType.unit,
      temperature: line.temperature,
      quantity: line.quantity,
      salePresentationId: line.salePresentationId,
      presentationDisplayName: line.presentationName,
      presentationConversionFactor: line.presentationConversionFactor,
      unitPriceCop: line.unitPriceCop,
    );
  }

  final legacyType = line.legacyUnitType ?? UnitType.unit;
  final factor = switch (legacyType) {
    UnitType.unit => 1,
    UnitType.sixpack => 6,
    UnitType.box => 24,
  };
  return CartItemModel(
    product: product,
    unitType: legacyType,
    temperature: line.temperature,
    quantity: line.quantity,
    salePresentationId: legacyType.value,
    presentationDisplayName: legacyType.label,
    presentationConversionFactor: factor,
    unitPriceCop: line.unitPriceCop,
  );
}
