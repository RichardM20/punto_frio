import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_kpi_card.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_me_deben_section.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_section_title.dart';

String _pctLabel(int? p) => p == null ? '—' : '$p %';

/// Columna de KPIs y bloques del resumen (snapshot + acciones mensuales stub).
class WeekSummaryBody extends StatelessWidget {
  const WeekSummaryBody({
    super.key,
    required this.snapshot,
    required this.monthActionsEnabled,
  });

  final WeekSummarySnapshot? snapshot;
  final bool monthActionsEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = snapshot;
    if (s == null) {
      return Semantics(
        container: true,
        label:
            'Sin datos del resumen. Desliza hacia abajo para actualizar o revisa la conexión.',
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Sin datos. Tira para actualizar o revisa la conexión.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    final v = s.totalVentasCop;
    final pctCmv = ratioPercentOverSales(v, s.cmvCop);
    final pctBruto = ratioPercentOverSales(v, s.margenBrutoCop);
    final pctGastos = ratioPercentOverSales(v, s.gastosOperativosCop);
    final pctNeto = ratioPercentOverSales(v, s.margenNetoCop);
    final pctInv = ratioPercentOverSales(v, s.inversionSugeridaCop);
    final pctDueno = ratioPercentOverSales(v, s.gananciaDuenoSugeridaCop);
    final pctInvBase = ratioPercentOfRepartoBase(
      s.baseRepartoCop,
      s.inversionSugeridaCop,
    );
    final pctDuenoBase = ratioPercentOfRepartoBase(
      s.baseRepartoCop,
      s.gananciaDuenoSugeridaCop,
    );

    final invSubtitle = pctInvBase != null
        ? 'Orientativo. ~$pctInvBase % del margen neto repartible (max(0, margen neto))'
        : 'Orientativo. ~40 % del margen neto repartible (max(0, margen neto))';
    final duenoSubtitle = pctDuenoBase != null
        ? 'Orientativo. ~$pctDuenoBase % del margen neto repartible (max(0, margen neto))'
        : 'Orientativo. ~60 % del margen neto repartible (max(0, margen neto))';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        WeekSummaryKpiCard(
          label: 'Cuánto vendí',
          subtitle: 'Total cobrado en el periodo seleccionado (suma de total final por venta)',
          amountCop: s.totalVentasCop,
          showHeaderPercent: false,
          trailingIcon: Icons.payments_outlined,
          amountUsePrimaryColor: true,
        ),
        WeekSummaryKpiCard(
          label: 'Cuánto debo',
          subtitle:
              'Snapshot actual: suma de deuda a proveedores (no filtrada por el periodo)',
          amountCop: s.totalOutstandingSuppliersCop,
          headerPercentText: _pctLabel(
            ratioPercentOverSales(v, s.totalOutstandingSuppliersCop),
          ),
          trailingIcon: Icons.account_balance_wallet_outlined,
        ),
        WeekSummaryMeDebenSection(snapshot: s, ventasTotalCop: v),
        WeekSummaryKpiCard(
          label: 'Cuánto dinero tengo',
          subtitle:
              'Snapshot actual: saldos en cuentas activas (no es cierre del periodo)',
          amountCop: s.liquidCashCop,
          headerPercentText: _pctLabel(
            ratioPercentOverSales(v, s.liquidCashCop),
          ),
          trailingIcon: Icons.savings_outlined,
        ),
        const WeekSummarySectionTitle(
          title: 'Rentabilidad del periodo',
          subtitle:
              'CMV, márgenes y gastos usan ventas y gastos del rango del selector; el % encabezado es sobre ventas del periodo.',
        ),
        WeekSummaryKpiCard(
          label: 'Costo de lo vendido (CMV)',
          subtitle:
              'Unidades vendidas × costo unitario según catálogo actual (no costo histórico al vender)',
          amountCop: s.cmvCop,
          headerPercentText: _pctLabel(pctCmv),
        ),
        WeekSummaryKpiCard(
          label: 'Margen bruto',
          subtitle: 'Ventas del periodo menos CMV',
          amountCop: s.margenBrutoCop,
          headerPercentText: _pctLabel(pctBruto),
        ),
        WeekSummaryKpiCard(
          label: 'Gastos operativos',
          subtitle: 'Gastos con fecha en el periodo seleccionado',
          amountCop: s.gastosOperativosCop,
          headerPercentText: _pctLabel(pctGastos),
          percentUseErrorColor: true,
        ),
        WeekSummaryKpiCard(
          label: 'Margen neto',
          subtitle: 'Margen bruto menos gastos del periodo',
          amountCop: s.margenNetoCop,
          headerPercentText: _pctLabel(pctNeto),
          variant: WeekSummaryKpiVariant.highlight,
          percentUseErrorColor: s.margenNetoCop < 0,
        ),
        WeekSummarySectionTitle(
          title: 'Reparto sugerido del periodo',
          subtitle:
              'Solo orientativo (no asesoría fiscal). Parte del margen neto repartible con enteros; el residuo va a inversión.',
          icon: Icons.pie_chart_outline,
        ),
        WeekSummaryKpiCard(
          label: 'Para inversión (negocio) — sugerido (40 %)',
          subtitle: invSubtitle,
          amountCop: s.inversionSugeridaCop,
          headerPercentText: _pctLabel(pctInv),
          variant: WeekSummaryKpiVariant.reparto,
        ),
        WeekSummaryKpiCard(
          label: 'Ganancia neta dueño — sugerido (60 %)',
          subtitle: duenoSubtitle,
          amountCop: s.gananciaDuenoSugeridaCop,
          headerPercentText: _pctLabel(pctDueno),
          variant: WeekSummaryKpiVariant.reparto,
        ),
        Semantics(
          container: true,
          label: monthActionsEnabled
              ? 'Disposición mensual del mes seleccionado. Recaudar y Reinvertir: próxima versión de la app.'
              : 'Disposición mensual. Selecciona el filtro Mes en el selector de periodo para habilitar esta sección.',
          child: Opacity(
            opacity: monthActionsEnabled ? 1 : 0.45,
            child: IgnorePointer(
              ignoring: !monthActionsEnabled,
              child: Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Text(
                        monthActionsEnabled
                            ? 'Disposición mensual (mes seleccionado). Recaudar y Reinvertir llegarán en la siguiente fase.'
                            : 'Selecciona un mes completo para recaudar o registrar reinversión',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      PrimaryButton(
                        label: 'Recaudar',
                        icon: Icons.account_balance,
                        onPressed: monthActionsEnabled ? () {} : null,
                      ),
                      OutlinedPrimaryButton(
                        label: 'Reinvertir ganancias',
                        icon: Icons.autorenew,
                        onPressed: monthActionsEnabled ? () {} : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.gavel_outlined,
                  size: 20,
                  color: theme.colorScheme.outline,
                ),
              ),
              Expanded(
                child: Text(
                  'Orientativo. No es asesoría contable ni fiscal. No garantiza efectivo disponible ni prioridad frente a proveedores.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
