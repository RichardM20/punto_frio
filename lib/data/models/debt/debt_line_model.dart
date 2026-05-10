import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';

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
  });

  final String id;
  final String productId;
  final String productNameSnapshot;
  final UnitType unitType;
  final Temperature temperature;
  final int quantity;
  final int unitsDiscounted;
  final int unitPriceCop;
  final int lineTotalCop;
  final int sortOrder;

  /// Parse desde subcolección `lines`.
  factory DebtLineModel.fromMap(Map<String, dynamic> m) {
    return DebtLineModel(
      id: (m['id'] as String?) ?? '',
      productId: (m['product_id'] as String?) ?? '',
      productNameSnapshot: (m['product_name_snapshot'] as String?) ?? '',
      unitType: UnitType.fromString(m['unit_type'] as String? ?? 'unit'),
      temperature: Temperature.fromString(m['temperature'] as String? ?? ''),
      quantity: (m['quantity'] as num?)?.toInt() ?? 0,
      unitsDiscounted: (m['units_discounted'] as num?)?.toInt() ?? 0,
      unitPriceCop: (m['unit_price_cop'] as num?)?.toInt() ?? 0,
      lineTotalCop: (m['line_total_cop'] as num?)?.toInt() ?? 0,
      sortOrder: (m['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}
