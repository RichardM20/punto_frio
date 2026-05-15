import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Bloque Recaudar / Reinvertir / historial (disposición mensual del dueño).
class WeekSummaryOwnerProfitDispositionCard extends StatelessWidget {
  const WeekSummaryOwnerProfitDispositionCard({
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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

    return Semantics(
      container: true,
      label: sectionEnabled
          ? 'Disposición mensual del mes seleccionado'
          : 'Disposición mensual. Selecciona filtro Mes.',
      child: Opacity(
        opacity: sectionEnabled ? 1 : 0.45,
        child: IgnorePointer(
          ignoring: !sectionEnabled,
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
                    statusMessage(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (dispositionLoading)
                    const LinearProgressIndicator(minHeight: 2),
                  PrimaryButton(
                    label: 'Recaudar',
                    icon: Icons.account_balance,
                    onPressed: buttonsEnabled ? onRecaudar : null,
                  ),
                  OutlinedPrimaryButton(
                    label: 'Reinvertir ganancias',
                    icon: Icons.autorenew,
                    onPressed: buttonsEnabled ? onReinvertir : null,
                  ),
                  OutlinedPrimaryButton(
                    label: 'Historial de disposiciones',
                    icon: Icons.history,
                    onPressed: onOpenHistory,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
