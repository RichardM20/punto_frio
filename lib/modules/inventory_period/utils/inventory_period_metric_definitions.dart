import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_snapshot.dart';

/// Variante visual del cuadro KPI de arqueo.
enum InventoryPeriodMetricTileVariant { normal, highlight, accent }

/// Identificadores de KPIs del arqueo de inventario.
enum InventoryPeriodMetricId {
  days,
  purchases,
  unitsSold,
  revenue,
  cmv,
  grossMargin,
  discount,
  netMargin,
}

/// Definición estática de copy y ayuda de un KPI.
class InventoryPeriodMetricDef {
  const InventoryPeriodMetricDef({
    required this.id,
    required this.shortLabel,
    required this.helpTitle,
    required this.helpBody,
    required this.icon,
    required this.accentColor,
  });

  final InventoryPeriodMetricId id;
  final String shortLabel;
  final String helpTitle;
  final String helpBody;
  final IconData icon;
  final Color accentColor;
}

/// Valor calculado de un KPI para pintar en UI.
class InventoryPeriodMetricValue {
  const InventoryPeriodMetricValue({
    required this.id,
    required this.amountCop,
    this.hintText,
    this.variant = InventoryPeriodMetricTileVariant.normal,
    this.amountUsePrimaryColor = false,
  });

  final InventoryPeriodMetricId id;
  final int amountCop;
  final String? hintText;
  final InventoryPeriodMetricTileVariant variant;
  final bool amountUsePrimaryColor;
}

const Map<InventoryPeriodMetricId, InventoryPeriodMetricDef>
    kInventoryPeriodMetricDefs = {
  InventoryPeriodMetricId.days: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.days,
    shortLabel: 'Días del periodo',
    helpTitle: 'Días del periodo',
    helpBody:
        'Cantidad de días calendario entre la apertura y el cierre del arqueo.',
    icon: Icons.calendar_today_outlined,
    accentColor: AppDesignColors.primary,
  ),
  InventoryPeriodMetricId.purchases: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.purchases,
    shortLabel: 'Compras del periodo',
    helpTitle: 'Compras registradas',
    helpBody:
        'Número de compras cargadas en la app durante el periodo del arqueo.',
    icon: Icons.shopping_cart_outlined,
    accentColor: AppDesignColors.secondary,
  ),
  InventoryPeriodMetricId.unitsSold: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.unitsSold,
    shortLabel: 'Unidades inferidas',
    helpTitle: 'Unidades vendidas (inferidas)',
    helpBody:
        'Por producto: inicial + compras − final. Solo suma unidades positivas.',
    icon: Icons.inventory_2_outlined,
    accentColor: AppDesignColors.primary,
  ),
  InventoryPeriodMetricId.revenue: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.revenue,
    shortLabel: 'Ingreso estimado',
    helpTitle: 'Ingreso estimado por conteo',
    helpBody:
        'Unidades inferidas × precio de venta de referencia (unidad base) al cierre.',
    icon: Icons.payments_outlined,
    accentColor: AppDesignColors.success,
  ),
  InventoryPeriodMetricId.cmv: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.cmv,
    shortLabel: 'CMV estimado',
    helpTitle: 'Costo de lo vendido (estimado)',
    helpBody: 'Unidades inferidas × costo unitario del catálogo al cierre.',
    icon: Icons.receipt_long_outlined,
    accentColor: AppDesignColors.warning,
  ),
  InventoryPeriodMetricId.grossMargin: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.grossMargin,
    shortLabel: 'Margen bruto',
    helpTitle: 'Margen bruto estimado',
    helpBody: 'Ingreso estimado menos CMV estimado.',
    icon: Icons.trending_up_outlined,
    accentColor: AppDesignColors.primary,
  ),
  InventoryPeriodMetricId.discount: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.discount,
    shortLabel: 'Descuento periodo',
    helpTitle: 'Descuento del periodo',
    helpBody:
        'Monto en COP que restas del margen bruto (mermas, cortesías u otros).',
    icon: Icons.discount_outlined,
    accentColor: AppDesignColors.error,
  ),
  InventoryPeriodMetricId.netMargin: InventoryPeriodMetricDef(
    id: InventoryPeriodMetricId.netMargin,
    shortLabel: 'Utilidad neta',
    helpTitle: 'Utilidad neta estimada',
    helpBody: 'Margen bruto menos descuento del periodo.',
    icon: Icons.savings_outlined,
    accentColor: AppDesignColors.primaryDark,
  ),
};

List<InventoryPeriodMetricValue> inventoryPeriodMetricValuesFromSnapshot(
  InventoryPeriodSnapshot snapshot,
) {
  final p = snapshot.period;
  return [
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.days,
      amountCop: p.daysInPeriod,
      hintText: '${p.daysInPeriod} días',
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.purchases,
      amountCop: p.purchasesTotalCostCop,
      hintText: '${p.purchaseCount} compras',
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.unitsSold,
      amountCop: p.totalInferredSoldUnits,
      hintText: '${p.totalInferredSoldUnits} u.',
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.revenue,
      amountCop: p.totalInferredRevenueCop,
      amountUsePrimaryColor: true,
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.cmv,
      amountCop: p.totalInferredCmvCop,
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.grossMargin,
      amountCop: p.grossMarginCop,
      variant: InventoryPeriodMetricTileVariant.highlight,
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.discount,
      amountCop: p.periodDiscountCop,
    ),
    InventoryPeriodMetricValue(
      id: InventoryPeriodMetricId.netMargin,
      amountCop: p.netMarginCop,
      variant: InventoryPeriodMetricTileVariant.accent,
    ),
  ];
}
