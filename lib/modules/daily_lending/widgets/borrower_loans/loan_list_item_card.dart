import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_loan_status_chip.dart';

/// Tarjeta de préstamo en historial mobile (Stitch 03).
class LoanListItemCard extends StatelessWidget {
  const LoanListItemCard({
    super.key,
    required this.loan,
    required this.onTap,
  });

  final DailyLoanModel loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPaid = loan.status == DailyLoanStatus.paid;
    final modeLabel =
        loan.interestMode == DailyLoanInterestMode.fixed ? 'Fijo' : 'Variable';
    final progress = loan.totalDueCop <= 0
        ? 0.0
        : (loan.paidAmountCop / loan.totalDueCop).clamp(0.0, 1.0);

    return Material(
      color: AppDesignColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${loan.principalCop.toCOP} · ${loan.interestRatePercent.toStringAsFixed(0)}%',
                      style: AppDesignTextStyles.semiboldInter14(),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        loan.remainingAmountCop.toCOP,
                        style: AppDesignTextStyles.boldInter14(
                          isPaid
                              ? AppDesignColors.onSurfaceMuted
                              : AppDesignColors.primary,
                        ),
                      ),
                      Text(
                        'Saldo restante',
                        style: AppDesignTextStyles.regularInter10(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (isPaid)
                    DailyLoanStatusChip(status: loan.status, compact: true)
                  else
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: AppDesignColors.primary,
                    ),
                  const SizedBox(width: 6),
                  Text(
                    isPaid ? 'Pagado · $modeLabel' : 'Activo · $modeLabel',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (!isPaid && loan.totalDueCop > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppDesignColors.surfaceContainerLow,
                    color: AppDesignColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
