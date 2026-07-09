import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Variante visual del cuadro KPI compacto.
enum WeekSummaryMetricTileVariant {
  normal,
  highlight,
  reparto,
  accentPrimary,
}

/// Identificadores de KPIs del resumen «Semana a semana».
enum WeekSummaryMetricId {
  vendi,
  cmv,
  meDeben,
  debo,
  liquidez,
  margenBruto,
  gastos,
  margenNeto,
  inversion,
  gananciaDueno,
}

/// Definición estática de copy y ayuda de un KPI.
class WeekSummaryMetricDef {
  const WeekSummaryMetricDef({
    required this.id,
    required this.shortLabel,
    required this.helpTitle,
    required this.helpBody,
    required this.icon,
    required this.accentColor,
    this.repartoShortDescription,
  });

  final WeekSummaryMetricId id;
  final String shortLabel;
  final String helpTitle;
  final String helpBody;
  final IconData icon;
  final Color accentColor;

  /// Párrafo breve para tarjetas grandes de reparto en web.
  final String? repartoShortDescription;
}

/// Valor calculado de un KPI para pintar en UI.
class WeekSummaryMetricValue {
  const WeekSummaryMetricValue({
    required this.id,
    required this.amountCop,
    this.percentOverSales,
    this.hintText,
    this.variant = WeekSummaryMetricTileVariant.normal,
    this.percentUseErrorColor = false,
    this.amountUsePrimaryColor = false,
  });

  final WeekSummaryMetricId id;
  final int amountCop;
  final int? percentOverSales;
  final String? hintText;
  final WeekSummaryMetricTileVariant variant;
  final bool percentUseErrorColor;
  final bool amountUsePrimaryColor;
}

String weekSummaryPctLabel(int? p) => p == null ? '—' : '$p %';

String weekSummaryPctHint(int? p) =>
    p == null ? '' : '$p % de ventas';

/// Catálogo de definiciones (labels cortos + textos del modal `?`).
const Map<WeekSummaryMetricId, WeekSummaryMetricDef> kWeekSummaryMetricDefs = {
  WeekSummaryMetricId.vendi: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.vendi,
    shortLabel: 'Cuánto vendí',
    helpTitle: 'Cuánto vendí',
    icon: Icons.payments_outlined,
    accentColor: AppDesignColors.primary,
    helpBody:
        'Es el total que ingresó por ventas en el periodo que elegiste (día, semana o mes). '
        'Los fiados no cuentan aquí hasta que el cliente pague.',
  ),
  WeekSummaryMetricId.cmv: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.cmv,
    shortLabel: 'Costo vendido',
    helpTitle: 'Costo de lo vendido',
    icon: Icons.inventory_2_outlined,
    accentColor: AppDesignColors.onSurfaceStrong,
    helpBody:
        'Es lo que te costó la mercancía que vendiste en el periodo. '
        'En ventas nuevas se usa el costo que tenían los productos al momento de registrar la venta. '
        'Ventas antiguas sin ese dato usan el precio de compra actual del catálogo.',
  ),
  WeekSummaryMetricId.meDeben: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.meDeben,
    shortLabel: 'Cuánto me deben',
    helpTitle: 'Cuánto me deben',
    icon: Icons.people_outline,
    accentColor: AppDesignColors.secondary,
    helpBody:
        'Es lo que te deben hoy los clientes en fiados con saldo pendiente. '
        'No depende del periodo del filtro: muestra el total actual. '
        'Puedes ver el detalle en Inventario → Deudores.',
  ),
  WeekSummaryMetricId.debo: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.debo,
    shortLabel: 'Cuánto debo',
    helpTitle: 'Cuánto debo',
    icon: Icons.account_balance_wallet_outlined,
    accentColor: AppDesignColors.error,
    helpBody:
        'Es lo que debes hoy a tus proveedores. '
        'Es el saldo actual de deudas, no solo lo generado en el periodo del filtro.',
  ),
  WeekSummaryMetricId.liquidez: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.liquidez,
    shortLabel: 'Dinero en caja',
    helpTitle: 'Cuánto dinero tengo',
    icon: Icons.savings_outlined,
    accentColor: AppDesignColors.primary,
    helpBody:
        'Es la suma del dinero en tus cuentas activas en este momento. '
        'No es lo que ganaste en el periodo: es lo que tienes disponible ahora.',
  ),
  WeekSummaryMetricId.margenBruto: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.margenBruto,
    shortLabel: 'Margen bruto',
    helpTitle: 'Margen bruto',
    icon: Icons.trending_up,
    accentColor: AppDesignColors.success,
    helpBody:
        'Es lo que queda de tus ventas del periodo después de restar el costo de lo vendido. '
        'Todavía no descuenta gastos como arriendo, servicios o nómina.',
  ),
  WeekSummaryMetricId.gastos: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.gastos,
    shortLabel: 'Gastos operativos',
    helpTitle: 'Gastos operativos',
    icon: Icons.receipt_long_outlined,
    accentColor: AppDesignColors.error,
    helpBody:
        'Suma de los gastos operativos que registraste con fecha dentro del periodo que elegiste.',
  ),
  WeekSummaryMetricId.margenNeto: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.margenNeto,
    shortLabel: 'Margen neto',
    helpTitle: 'Margen neto',
    icon: Icons.insights_outlined,
    accentColor: AppDesignColors.primaryDark,
    helpBody:
        'Es la utilidad del periodo después de restar los gastos operativos al margen bruto. '
        'Si sale negativo, en ese periodo los gastos superaron lo que dejaron las ventas.',
  ),
  WeekSummaryMetricId.inversion: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.inversion,
    shortLabel: 'Para inversión',
    helpTitle: 'Para inversión en el negocio',
    icon: Icons.autorenew,
    accentColor: AppDesignColors.primary,
    helpBody:
        'Sugerencia orientativa: si el mes cerró con utilidad neta positiva, '
        'aproximadamente el $kWeekSummaryReinversionSharePercent % de esa utilidad '
        'podría destinarse a reinvertir en el negocio (por ejemplo, comprar más inventario). '
        'Si no hubo utilidad, la cifra es cero. No es asesoría fiscal ni garantiza que tengas ese efectivo libre.',
    repartoShortDescription:
        'Parte sugerida para compras, inventario y fortalecer la operación del negocio.',
  ),
  WeekSummaryMetricId.gananciaDueno: WeekSummaryMetricDef(
    id: WeekSummaryMetricId.gananciaDueno,
    shortLabel: 'Ganancia dueño',
    helpTitle: 'Ganancia sugerida del dueño',
    icon: Icons.paid_outlined,
    accentColor: AppDesignColors.secondary,
    helpBody:
        'Sugerencia orientativa: si el mes cerró con utilidad neta positiva, '
        'aproximadamente el $kWeekSummaryOwnerSharePercent % de esa utilidad '
        'podría destinarse al dueño. Si no hubo utilidad, la cifra es cero. '
        'No es asesoría fiscal. Con filtro Mes puedes registrar si recaudas o reinviertes esa parte.',
    repartoShortDescription:
        'Parte sugerida que el dueño podría retirar según la utilidad del periodo.',
  ),
};

/// Orden de KPIs por sección en mobile y web.
const List<WeekSummaryMetricId> kWeekSummaryResumenMetricIds = [
  WeekSummaryMetricId.vendi,
  WeekSummaryMetricId.cmv,
  WeekSummaryMetricId.meDeben,
  WeekSummaryMetricId.debo,
  WeekSummaryMetricId.liquidez,
];

const List<WeekSummaryMetricId> kWeekSummaryRentabilityMetricIds = [
  WeekSummaryMetricId.margenBruto,
  WeekSummaryMetricId.gastos,
  WeekSummaryMetricId.margenNeto,
];

const List<WeekSummaryMetricId> kWeekSummaryRepartoMetricIds = [
  WeekSummaryMetricId.inversion,
  WeekSummaryMetricId.gananciaDueno,
];

/// Construye valores de KPIs a partir del [snapshot].
List<WeekSummaryMetricValue> weekSummaryMetricValues(WeekSummarySnapshot s) {
  final v = s.totalVentasCop;
  return [
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.vendi,
      amountCop: s.totalVentasCop,
      amountUsePrimaryColor: true,
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.cmv,
      amountCop: s.cmvCop,
      percentOverSales: ratioPercentOverSales(v, s.cmvCop),
      hintText: weekSummaryPctHint(ratioPercentOverSales(v, s.cmvCop)),
      percentUseErrorColor: (ratioPercentOverSales(v, s.cmvCop) ?? 0) > 100,
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.meDeben,
      amountCop: s.totalOpenDebtsRemainingCop,
      percentOverSales: ratioPercentOverSales(v, s.totalOpenDebtsRemainingCop),
      hintText: weekSummaryPctHint(
        ratioPercentOverSales(v, s.totalOpenDebtsRemainingCop),
      ),
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.debo,
      amountCop: s.totalOutstandingSuppliersCop,
      percentOverSales: ratioPercentOverSales(v, s.totalOutstandingSuppliersCop),
      hintText: weekSummaryPctHint(
        ratioPercentOverSales(v, s.totalOutstandingSuppliersCop),
      ),
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.liquidez,
      amountCop: s.liquidCashCop,
      percentOverSales: ratioPercentOverSales(v, s.liquidCashCop),
      hintText: 'En cuentas activas',
      amountUsePrimaryColor: true,
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.margenBruto,
      amountCop: s.margenBrutoCop,
      percentOverSales: ratioPercentOverSales(v, s.margenBrutoCop),
      hintText: weekSummaryPctHint(ratioPercentOverSales(v, s.margenBrutoCop)),
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.gastos,
      amountCop: s.gastosOperativosCop,
      percentOverSales: ratioPercentOverSales(v, s.gastosOperativosCop),
      hintText: weekSummaryPctHint(
        ratioPercentOverSales(v, s.gastosOperativosCop),
      ),
      percentUseErrorColor: true,
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.margenNeto,
      amountCop: s.margenNetoCop,
      percentOverSales: ratioPercentOverSales(v, s.margenNetoCop),
      hintText: weekSummaryPctHint(ratioPercentOverSales(v, s.margenNetoCop)),
      variant: WeekSummaryMetricTileVariant.highlight,
      percentUseErrorColor: s.margenNetoCop < 0,
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.inversion,
      amountCop: s.inversionSugeridaCop,
      percentOverSales: ratioPercentOverSales(v, s.inversionSugeridaCop),
      hintText: _repartoHint(
        s.baseRepartoCop,
        s.inversionSugeridaCop,
        kWeekSummaryReinversionSharePercent,
      ),
      variant: WeekSummaryMetricTileVariant.reparto,
    ),
    WeekSummaryMetricValue(
      id: WeekSummaryMetricId.gananciaDueno,
      amountCop: s.gananciaDuenoSugeridaCop,
      percentOverSales: ratioPercentOverSales(v, s.gananciaDuenoSugeridaCop),
      hintText: _repartoHint(
        s.baseRepartoCop,
        s.gananciaDuenoSugeridaCop,
        kWeekSummaryOwnerSharePercent,
      ),
      variant: WeekSummaryMetricTileVariant.reparto,
    ),
  ];
}

WeekSummaryMetricValue? weekSummaryMetricValue(
  WeekSummarySnapshot s,
  WeekSummaryMetricId id,
) {
  for (final m in weekSummaryMetricValues(s)) {
    if (m.id == id) return m;
  }
  return null;
}

String _repartoHint(int baseRepartoCop, int valueCop, int nominalPercent) {
  final pct = ratioPercentOfRepartoBase(baseRepartoCop, valueCop);
  if (pct != null) return '~$pct % de la utilidad';
  return '~$nominalPercent % sugerido';
}
