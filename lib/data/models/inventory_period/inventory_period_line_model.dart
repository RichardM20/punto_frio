import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Línea de arqueo por producto bajo `inventory_periods/{id}/lines/{product_id}`.
class InventoryPeriodLineModel {
  const InventoryPeriodLineModel({
    required this.productId,
    required this.productName,
    required this.openingUnits,
    required this.closingUnits,
    required this.purchasedUnits,
    required this.inferredSoldUnits,
    required this.referenceSalePricePerUnitCop,
    required this.referenceCostPerUnitCop,
    required this.inferredRevenueCop,
    required this.inferredCmvCop,
    required this.inferredMarginCop,
    required this.hasCountAnomaly,
    required this.missingSalePrice,
  });

  final String productId;
  final String productName;
  final int openingUnits;
  final int closingUnits;
  final int purchasedUnits;
  final int inferredSoldUnits;
  final int referenceSalePricePerUnitCop;
  final int referenceCostPerUnitCop;
  final int inferredRevenueCop;
  final int inferredCmvCop;
  final int inferredMarginCop;
  final bool hasCountAnomaly;
  final bool missingSalePrice;

  factory InventoryPeriodLineModel.fromFirestore(
    Map<String, dynamic> data,
    String productId,
  ) {
    return InventoryPeriodLineModel(
      productId: productId,
      productName: (data['product_name'] as String?)?.trim() ?? '',
      openingUnits: (data['opening_units'] as num?)?.toInt() ?? 0,
      closingUnits: (data['closing_units'] as num?)?.toInt() ?? 0,
      purchasedUnits: (data['purchased_units'] as num?)?.toInt() ?? 0,
      inferredSoldUnits: (data['inferred_sold_units'] as num?)?.toInt() ?? 0,
      referenceSalePricePerUnitCop:
          (data['reference_sale_price_per_unit_cop'] as num?)?.toInt() ?? 0,
      referenceCostPerUnitCop:
          (data['reference_cost_per_unit_cop'] as num?)?.toInt() ?? 0,
      inferredRevenueCop: (data['inferred_revenue_cop'] as num?)?.toInt() ?? 0,
      inferredCmvCop: (data['inferred_cmv_cop'] as num?)?.toInt() ?? 0,
      inferredMarginCop: (data['inferred_margin_cop'] as num?)?.toInt() ?? 0,
      hasCountAnomaly: data['has_count_anomaly'] == true,
      missingSalePrice: data['missing_sale_price'] == true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'product_id': productId,
      'product_name': productName,
      'opening_units': openingUnits,
      'closing_units': closingUnits,
      'purchased_units': purchasedUnits,
      'inferred_sold_units': inferredSoldUnits,
      'reference_sale_price_per_unit_cop': referenceSalePricePerUnitCop,
      'reference_cost_per_unit_cop': referenceCostPerUnitCop,
      'inferred_revenue_cop': inferredRevenueCop,
      'inferred_cmv_cop': inferredCmvCop,
      'inferred_margin_cop': inferredMarginCop,
      'has_count_anomaly': hasCountAnomaly,
      'missing_sale_price': missingSalePrice,
    };
  }
}
