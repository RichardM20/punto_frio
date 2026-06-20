import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_closed/cash_shift_closed_history_empty.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_closed/cash_shift_closed_shift_history_tile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_main_account_balance_card.dart';

class CashShiftClosedWeb extends StatelessWidget {
  const CashShiftClosedWeb({
    super.key,
    this.lastClosedAt,
    this.lastClosedBalanceCop,
    required this.mainAccountBalanceCop,
    required this.closedShifts,
    required this.onOpenPressed,
    this.canOpenShift = true,
    this.openBlockedMessage,
  });

  final DateTime? lastClosedAt;
  final int? lastClosedBalanceCop;
  final int mainAccountBalanceCop;
  final List<CashShiftModel> closedShifts;
  final VoidCallback onOpenPressed;
  final bool canOpenShift;
  final String? openBlockedMessage;

  @override
  Widget build(BuildContext context) {
    final historyItems = closedShifts.take(10).toList();

    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppDesignColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppDesignColors.onSurface04,
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppDesignColors.primaryExtraLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_outline,
                          color: AppDesignColors.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Caja cerrada',
                        style: AppDesignTextStyles.semiboldInter20(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'El turno actual se encuentra cerrado. Inicia un nuevo turno para registrar ventas.',
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppDesignColors.primaryExtraLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'ÚLTIMO CIERRE',
                              style: AppDesignTextStyles.semiboldInter12(
                                AppDesignColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lastClosedAt != null
                                  ? formatShortDateTime(lastClosedAt!)
                                  : 'Sin cierres previos',
                              style: AppDesignTextStyles.semiboldInter12(
                                AppDesignColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lastClosedBalanceCop != null
                                  ? 'Saldo final: ${lastClosedBalanceCop!.toCOP}'
                                  : 'Saldo final: —',
                              style: AppDesignTextStyles.semiboldInter12(
                                AppDesignColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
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
                              color: AppDesignColors.warning.withValues(
                                alpha: 0.25,
                              ),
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
                      const SizedBox(height: 16),
                      CashShiftMainAccountBalanceCard(
                        balanceCop: mainAccountBalanceCop,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppDesignColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppDesignColors.onSurface04,
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Historial de turnos',
                        style: AppDesignTextStyles.semiboldInter14(
                          AppDesignColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (historyItems.isEmpty)
                        const CashShiftClosedHistoryEmpty(compact: true)
                      else
                        ...historyItems.map(
                          (shift) => CashShiftClosedShiftHistoryTile(
                            shift: shift,
                            onTap: () => openClosedShiftReportFlow(shift),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
