import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_kpi_card.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_me_deben_section.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_owner_profit_disposition_card.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/week_summary_section_title.dart';

String _pctLabel(int? p) => p == null ? '—' : '$p %';

/// Columna de KPIs y bloques del resumen (snapshot + acciones mensuales stub).
class WeekSummaryBody extends StatelessWidget {
  const WeekSummaryBody({
    super.key,
    required this.snapshot,
    required this.showOwnerProfitDisposition,
    required this.calendarMonthKey,
    required this.dispositionStatus,
    required this.monthFilterActive,
    required this.canRecordDisposition,
    required this.dispositionLoading,
    required this.dispositionSubmitting,
    required this.onRecaudar,
    required this.onReinvertir,
    required this.onOpenHistory,
  });

  final WeekSummarySnapshot? snapshot;
  final bool showOwnerProfitDisposition;
  final String? calendarMonthKey;
  final OwnerProfitDispositionStatus dispositionStatus;
  final bool monthFilterActive;
  final bool canRecordDisposition;
  final bool dispositionLoading;
  final bool dispositionSubmitting;
  final VoidCallback onRecaudar;
  final VoidCallback onReinvertir;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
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
            style: AppDesignTextStyles.regularInter14(),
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
        : 'Orientativo. ~75 % del margen neto repartible (max(0, margen neto))';
    final duenoSubtitle = pctDuenoBase != null
        ? 'Orientativo. ~$pctDuenoBase % del margen neto repartible (max(0, margen neto))'
        : 'Orientativo. ~25 % del margen neto repartible (max(0, margen neto))';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        WeekSummaryKpiCard(
          label: 'Cuánto vendí',
          subtitle:
              'Total cobrado en el periodo seleccionado (suma de total final por venta)',
          amountCop: s.totalVentasCop,
          showHeaderPercent: false,
          trailingIcon: Icons.payments_outlined,
          amountUsePrimaryColor: true,
        ),
        WeekSummaryKpiCard(
          label: 'Cuánto debo',
          subtitle: 'Suma de deuda a proveedores (no filtrada por el periodo)',
          amountCop: s.totalOutstandingSuppliersCop,
          headerPercentText: _pctLabel(
            ratioPercentOverSales(v, s.totalOutstandingSuppliersCop),
          ),
          trailingIcon: Icons.account_balance_wallet_outlined,
        ),
        WeekSummaryMeDebenSection(snapshot: s, ventasTotalCop: v),
        WeekSummaryKpiCard(
          label: 'Cuánto dinero tengo',
          subtitle: 'Saldos en cuentas activas (no es cierre del periodo)',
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
          label: 'Para inversión (negocio) — sugerido (75 %)',
          subtitle: invSubtitle,
          amountCop: s.inversionSugeridaCop,
          headerPercentText: _pctLabel(pctInv),
          variant: WeekSummaryKpiVariant.reparto,
        ),
        WeekSummaryKpiCard(
          label: 'Ganancia neta dueño — sugerido (25 %)',
          subtitle: duenoSubtitle,
          amountCop: s.gananciaDuenoSugeridaCop,
          headerPercentText: _pctLabel(pctDueno),
          variant: WeekSummaryKpiVariant.reparto,
        ),
        if (showOwnerProfitDisposition)
          WeekSummaryOwnerProfitDispositionCard(
            calendarMonthKey: calendarMonthKey,
            dispositionStatus: dispositionStatus,
            monthFilterActive: monthFilterActive,
            canRecord: canRecordDisposition,
            dispositionLoading: dispositionLoading,
            dispositionSubmitting: dispositionSubmitting,
            onRecaudar: onRecaudar,
            onReinvertir: onReinvertir,
            onOpenHistory: onOpenHistory,
          ),
      ],
    );
  }
}
