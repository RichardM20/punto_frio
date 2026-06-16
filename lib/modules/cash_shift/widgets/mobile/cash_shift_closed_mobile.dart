// lib/screens/cash_shift_closed_mobile.dart
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

class CashShiftClosedMobile extends StatelessWidget {
  const CashShiftClosedMobile({
    super.key,
    this.lastClosedLabel,
    required this.closedShifts,
    required this.onOpenPressed,
  });

  final String? lastClosedLabel;
  final List<CashShiftModel> closedShifts;
  final VoidCallback onOpenPressed;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppDesignColors.onSurface04,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppDesignColors.primaryExtraLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline,
                    color: AppDesignColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Caja cerrada',
                  style: AppDesignTextStyles.semiboldInter20(
                    AppDesignColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lastClosedLabel ??
                      'No hay turnos cerrados registrados todavía.',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Abrir caja',
                  icon: Icons.lock_open,
                  onPressed: onOpenPressed,
                  height: 48,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Historial de turnos',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          if (closedShifts.isEmpty)
            Text(
              'Aún no hay cierres en el historial.',
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            )
          else
            ...closedShifts.take(10).map(_buildHistoryTile),
        ],
      ),
    );
  }

  Widget _buildHistoryTile(CashShiftModel shift) {
    final opened = shift.openedAt;
    final closed = shift.closedAt;
    final dateLabel = opened != null && closed != null
        ? '${formatDayMonthAbbrYearEs(opened)} · ${formatHourAmPm(opened)} – ${formatHourAmPm(closed)}'
        : shift.id;
    final totalVariance = shift.variances.values.fold<int>(0, (s, v) => s + v);
    final squared = totalVariance == 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  squared ? r'$ 0' : 'Diferencia ${totalVariance.toCOP}',
                  style: AppDesignTextStyles.semiboldInter14(
                    squared ? AppDesignColors.onSuccess : AppDesignColors.error,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: squared
                  ? AppDesignColors.successSurface
                  : AppDesignColors.errorSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              squared ? 'Cuadrado' : 'Con diferencia',
              style: AppDesignTextStyles.semiboldInter11(
                squared ? AppDesignColors.onSuccess : AppDesignColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
