import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/export_daily_loan_statement_pdf.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_loan_status_chip.dart';

/// Resumen financiero de un préstamo (Stitch 05).
class LoanSummaryCard extends StatelessWidget {
  const LoanSummaryCard({
    super.key,
    required this.loan,
    this.compact = true,
  });

  final DailyLoanModel loan;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!compact) {
      return _WebSummary(loan: loan);
    }
    return _MobileSummary(loan: loan);
  }
}

class _MobileSummary extends StatelessWidget {
  const _MobileSummary({required this.loan});

  final DailyLoanModel loan;

  @override
  Widget build(BuildContext context) {
    return DailyLendingSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  loan.borrowerName,
                  style: AppDesignTextStyles.boldInter16(
                    AppDesignColors.primary,
                  ),
                ),
              ),
              DailyLoanStatusChip(status: loan.status, compact: true),
            ],
          ),
          const SizedBox(height: 12),
          _metricGrid(loan),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppDesignColors.divider),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo pendiente',
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      loan.remainingAmountCop.toCOP,
                      style: AppDesignTextStyles.extraBoldManrope28(
                        AppDesignColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              OutlinedPrimaryButton(
                fullWidth: false,
                height: 40,
                label: 'Descargar PDF',
                icon: Icons.download_outlined,
                color: AppDesignColors.primary,
                onPressed: () => exportDailyLoanStatementPdf(loan.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricGrid(DailyLoanModel loan) {
    if (loan.hideInterestBreakdown) {
      return Row(
        children: [
          Expanded(
            child: _metric('Total pactado', loan.totalDueCop.toCOP, emphasized: true),
          ),
          Expanded(child: _metric('Pagado', loan.paidAmountCop.toCOP)),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _metric('Capital', loan.principalCop.toCOP)),
            Expanded(
              child: _metric(
                'Interés (${loan.interestRatePercent.toStringAsFixed(0)}% c/u)',
                loan.totalInterestCop.toCOP,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _metric('Total', loan.totalDueCop.toCOP)),
            Expanded(child: _metric('Pagado', loan.paidAmountCop.toCOP)),
          ],
        ),
      ],
    );
  }

  Widget _metric(String label, String value, {bool emphasized = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: emphasized
              ? AppDesignTextStyles.boldInter16(AppDesignColors.primary)
              : AppDesignTextStyles.semiboldInter14(),
        ),
      ],
    );
  }
}

class _WebSummary extends StatelessWidget {
  const _WebSummary({required this.loan});

  final DailyLoanModel loan;

  @override
  Widget build(BuildContext context) {
    return DailyLendingSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RESUMEN FINANCIERO',
            style: AppDesignTextStyles.semiboldInter11(
              AppDesignColors.onSurfaceVariant,
            ).copyWith(letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          if (loan.hideInterestBreakdown) ...[
            _row(
              'Total pactado',
              loan.totalDueCop.toCOP,
              valueStyle: AppDesignTextStyles.boldInter16(
                AppDesignColors.primary,
              ),
            ),
            _row(
              'Pagado',
              loan.paidAmountCop.toCOP,
              valueColor: AppDesignColors.warning,
            ),
          ] else ...[
            _row('Capital', loan.principalCop.toCOP),
            _row(
              'Interés (${loan.interestRatePercent.toStringAsFixed(0)}% por cuota)',
              loan.totalInterestCop.toCOP,
            ),
            _row('Total', loan.totalDueCop.toCOP),
            _row(
              'Pagado',
              loan.paidAmountCop.toCOP,
              valueColor: AppDesignColors.warning,
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pendiente',
                  style: AppDesignTextStyles.semiboldInter14(),
                ),
                Text(
                  loan.remainingAmountCop.toCOP,
                  style: AppDesignTextStyles.boldInter18(
                    AppDesignColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedPrimaryButton(
            height: 44,
            label: 'Exportar PDF',
            icon: Icons.picture_as_pdf_outlined,
            color: AppDesignColors.primary,
            onPressed: () => exportDailyLoanStatementPdf(loan.id),
          ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    Color? valueColor,
    TextStyle? valueStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppDesignTextStyles.regularInter13()),
          Text(
            value,
            style: valueStyle ?? AppDesignTextStyles.semiboldInter14(valueColor),
          ),
        ],
      ),
    );
  }
}
