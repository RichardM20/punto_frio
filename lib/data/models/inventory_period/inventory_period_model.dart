import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_status.dart';

/// Cabecera de un arqueo de inventario (`inventory_periods`).
class InventoryPeriodModel {
  const InventoryPeriodModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.openedByName,
    required this.openedAt,
    this.closedAt,
    this.closedByName,
    this.periodDiscountCop = 0,
    this.totalInferredRevenueCop = 0,
    this.totalInferredCmvCop = 0,
    this.grossMarginCop = 0,
    this.netMarginCop = 0,
    this.totalInferredSoldUnits = 0,
    this.purchaseCount = 0,
    this.purchasesTotalCostCop = 0,
    this.daysInPeriod = 0,
    this.anomalyProductCount = 0,
  });

  final String id;
  final String userId;
  final InventoryPeriodStatus status;
  final String openedByName;
  final DateTime? openedAt;
  final DateTime? closedAt;
  final String? closedByName;
  final int periodDiscountCop;
  final int totalInferredRevenueCop;
  final int totalInferredCmvCop;
  final int grossMarginCop;
  final int netMarginCop;
  final int totalInferredSoldUnits;
  final int purchaseCount;
  final int purchasesTotalCostCop;
  final int daysInPeriod;
  final int anomalyProductCount;

  factory InventoryPeriodModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    return InventoryPeriodModel(
      id: id,
      userId: (data['user_id'] as String?)?.trim() ?? '',
      status: InventoryPeriodStatus.fromFirestore(data['status'] as String?),
      openedByName: (data['opened_by_name'] as String?)?.trim() ?? '',
      openedAt: dateTimeFromFirestoreField(data['opened_at']),
      closedAt: dateTimeFromFirestoreField(data['closed_at']),
      closedByName: (data['closed_by_name'] as String?)?.trim(),
      periodDiscountCop: (data['period_discount_cop'] as num?)?.toInt() ?? 0,
      totalInferredRevenueCop:
          (data['total_inferred_revenue_cop'] as num?)?.toInt() ?? 0,
      totalInferredCmvCop: (data['total_inferred_cmv_cop'] as num?)?.toInt() ?? 0,
      grossMarginCop: (data['gross_margin_cop'] as num?)?.toInt() ?? 0,
      netMarginCop: (data['net_margin_cop'] as num?)?.toInt() ?? 0,
      totalInferredSoldUnits:
          (data['total_inferred_sold_units'] as num?)?.toInt() ?? 0,
      purchaseCount: (data['purchase_count'] as num?)?.toInt() ?? 0,
      purchasesTotalCostCop:
          (data['purchases_total_cost_cop'] as num?)?.toInt() ?? 0,
      daysInPeriod: (data['days_in_period'] as num?)?.toInt() ?? 0,
      anomalyProductCount: (data['anomaly_product_count'] as num?)?.toInt() ?? 0,
    );
  }
}
