import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_closed/cash_shift_closed_history_empty.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_closed/cash_shift_closed_shift_history_tile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_main_account_balance_card.dart';

class CashShiftClosedMobile extends StatelessWidget {
  const CashShiftClosedMobile({
    super.key,
    this.lastClosedLabel,
    required this.mainAccountBalanceCop,
    required this.closedShifts,
    required this.onOpenPressed,
    this.canOpenShift = true,
    this.openBlockedMessage,
  });

  final String? lastClosedLabel;
  final int mainAccountBalanceCop;
  final List<CashShiftModel> closedShifts;
  final VoidCallback onOpenPressed;
  final bool canOpenShift;
  final String? openBlockedMessage;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Caja cerrada
          Container(
            padding: const EdgeInsets.all(16),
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
                if (openBlockedMessage != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppDesignColors.warningSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppDesignColors.warning.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.schedule,
                          color: AppDesignColors.warning,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            openBlockedMessage!,
                            style: AppDesignTextStyles.regularInter13(
                              AppDesignColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                PrimaryButton(
                  label: 'Abrir caja',
                  icon: Icons.lock_open,
                  onPressed: canOpenShift ? onOpenPressed : null,
                  height: 48,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          /// Base disponible para nuevos turnos
          CashShiftMainAccountBalanceCard(balanceCop: mainAccountBalanceCop),
          const SizedBox(height: 16),

          /// Historial de turnos
          Text(
            'Historial de turnos',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          if (closedShifts.isEmpty)
            const CashShiftClosedHistoryEmpty()
          else
            ...closedShifts.take(10).map(
              (shift) => CashShiftClosedShiftHistoryTile(
                shift: shift,
                onTap: () => openClosedShiftReportFlow(shift),
              ),
            ),
        ],
      ),
    );
  }
}
