import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_line_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_model.dart';

/// Resumen calculado de un arqueo cerrado (o preview antes de persistir).
class InventoryPeriodSnapshot {
  const InventoryPeriodSnapshot({
    required this.period,
    required this.lines,
  });

  final InventoryPeriodModel period;
  final List<InventoryPeriodLineModel> lines;

  int get totalInferredRevenueCop => period.totalInferredRevenueCop;
  int get totalInferredCmvCop => period.totalInferredCmvCop;
  int get grossMarginCop => period.grossMarginCop;
  int get netMarginCop => period.netMarginCop;
  int get periodDiscountCop => period.periodDiscountCop;
  int get totalInferredSoldUnits => period.totalInferredSoldUnits;
  int get purchaseCount => period.purchaseCount;
  int get purchasesTotalCostCop => period.purchasesTotalCostCop;
  int get daysInPeriod => period.daysInPeriod;
  int get anomalyProductCount => period.anomalyProductCount;

  List<InventoryPeriodLineModel> get anomalyLines =>
      lines.where((l) => l.hasCountAnomaly).toList();
}
