import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/open_register_loan_payment.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_installments_detail_table.dart';

/// Plan de cuotas del préstamo (tabla unificada mobile/web).
class LoanDetailInstallmentsSection extends StatelessWidget {
  const LoanDetailInstallmentsSection({
    super.key,
    required this.installments,
    required this.loan,
    required this.compact,
  });

  final List<DailyLoanInstallmentModel> installments;
  final DailyLoanModel loan;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final rows = buildInstallmentRowViews(
      installments: installments,
      paidAmountCop: loan.paidAmountCop,
    );
    final currentDue = resolveCurrentInstallmentDue(
      installments: installments,
      paidAmountCop: loan.paidAmountCop,
      remainingAmountCop: loan.remainingAmountCop,
    );
    final paidCount =
        rows.where((r) => r.status == DailyLoanInstallmentRowStatus.paid).length;
    final canPay = loan.isActive && currentDue != null;

    DailyLoanInstallmentRowView? currentRowView;
    for (final r in rows) {
      if (r.isCurrent) {
        currentRowView = r;
        break;
      }
    }
    final hasPartialOnCurrent = currentRowView != null &&
        currentRowView.paidOnInstallmentCop > 0 &&
        currentRowView.remainingOnInstallmentCop > 0;

    String currentDueLabel(DailyLoanInstallmentDueInfo due) {
      final base =
          'Cuota sugerida: #${due.installment.installmentNumber} · '
          '${formatDayMonthAbbrYearEs(due.installment.dueDate)} · ';
      final partialRow = currentRowView;
      if (hasPartialOnCurrent && partialRow != null) {
        return '$base'
            'Falta ${due.amountDueCop.toCOP} '
            '(pagado ${partialRow.paidOnInstallmentCop.toCOP})';
      }
      return '$base${due.amountDueCop.toCOP}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (currentDue != null && loan.isActive)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: openRegisterLoanPayment,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        currentDueLabel(currentDue),
                        style: AppDesignTextStyles.semiboldInter13(
                          AppDesignColors.primary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppDesignColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (!compact)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Progreso: $paidCount/${installments.length} cuotas',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
        LoanInstallmentsDetailTable(
          rows: rows,
          hideInterestBreakdown: loan.hideInterestBreakdown,
          showStatusColumn: !compact,
          onCurrentInstallmentTap: canPay ? openRegisterLoanPayment : null,
        ),
      ],
    );
  }
}
