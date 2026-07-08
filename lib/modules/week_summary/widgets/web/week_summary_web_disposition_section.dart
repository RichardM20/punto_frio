import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Sección web de Recaudar / Reinvertir con CTAs centrados y disclaimer.
class WeekSummaryWebDispositionSection extends StatelessWidget {
  const WeekSummaryWebDispositionSection({
    super.key,
    required this.calendarMonthKey,
    required this.dispositionStatus,
    required this.monthFilterActive,
    required this.canRecord,
    required this.dispositionLoading,
    required this.dispositionSubmitting,
    required this.onRecaudar,
    required this.onReinvertir,
    required this.onOpenHistory,
    required this.visible,
  });

  final String? calendarMonthKey;
  final OwnerProfitDispositionStatus dispositionStatus;
  final bool monthFilterActive;
  final bool canRecord;
  final bool dispositionLoading;
  final bool dispositionSubmitting;
  final VoidCallback onRecaudar;
  final VoidCallback onReinvertir;
  final VoidCallback onOpenHistory;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    final sectionEnabled = monthFilterActive;
    final buttonsEnabled = canRecord && !dispositionSubmitting;

    String statusMessage() {
      if (!monthFilterActive) {
        return 'Selecciona un mes completo para recaudar o registrar reinversión';
      }
      if (dispositionLoading) {
        return 'Consultando disposición del mes…';
      }
      return switch (dispositionStatus) {
        OwnerProfitDispositionStatus.pending =>
          'Mes $calendarMonthKey · aún sin recaudar ni reinvertir',
        OwnerProfitDispositionStatus.withdrawn =>
          'Mes $calendarMonthKey · ya registraste un retiro',
        OwnerProfitDispositionStatus.reinvested =>
          'Mes $calendarMonthKey · ya registraste reinversión de ganancias',
      };
    }

    return Opacity(
      opacity: sectionEnabled ? 1 : 0.45,
      child: IgnorePointer(
        ignoring: !sectionEnabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            const Divider(color: AppDesignColors.outlineVariant),
            Text(
              statusMessage(),
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            if (dispositionLoading)
              const LinearProgressIndicator(minHeight: 2),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                PrimaryButton(
                  label: 'Recaudar utilidades',
                  icon: Icons.account_balance,
                  onPressed: buttonsEnabled ? onRecaudar : null,
                ),
                OutlinedPrimaryButton(
                  label: 'Reinvertir ganancias',
                  icon: Icons.autorenew,
                  onPressed: buttonsEnabled ? onReinvertir : null,
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              children: [
                LinkTextButton(
                  label: 'Historial de disposiciones',
                  onPressed: onOpenHistory,
                ),
              ],
            ),
            const Divider(color: AppDesignColors.outlineVariant),
            Text(
              'Los valores son sugerencias orientativas según las ventas, gastos y utilidad del periodo. '
              'No sustituyen contabilidad ni asesoría fiscal.',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.regularInter11(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
