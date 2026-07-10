import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_line_model.dart';

/// Datos ya calculados para cerrar un periodo de arqueo.
class CloseInventoryPeriodParams {
  const CloseInventoryPeriodParams({
    required this.periodId,
    required this.userId,
    required this.closedByName,
    required this.periodDiscountCop,
    required this.lines,
    required this.totalInferredRevenueCop,
    required this.totalInferredCmvCop,
    required this.grossMarginCop,
    required this.netMarginCop,
    required this.totalInferredSoldUnits,
    required this.purchaseCount,
    required this.purchasesTotalCostCop,
    required this.daysInPeriod,
    required this.anomalyProductCount,
  });

  final String periodId;
  final String userId;
  final String closedByName;
  final int periodDiscountCop;
  final List<InventoryPeriodLineModel> lines;
  final int totalInferredRevenueCop;
  final int totalInferredCmvCop;
  final int grossMarginCop;
  final int netMarginCop;
  final int totalInferredSoldUnits;
  final int purchaseCount;
  final int purchasesTotalCostCop;
  final int daysInPeriod;
  final int anomalyProductCount;
}
