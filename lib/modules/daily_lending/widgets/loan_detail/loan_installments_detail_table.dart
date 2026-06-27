import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_loan_status_chip.dart';

/// Tabla del plan de cuotas en detalle (mismo estilo que el preview al crear).
class LoanInstallmentsDetailTable extends StatelessWidget {
  const LoanInstallmentsDetailTable({
    super.key,
    required this.rows,
    required this.hideInterestBreakdown,
    this.showStatusColumn = true,
    this.onCurrentInstallmentTap,
  });

  final List<DailyLoanInstallmentRowView> rows;
  final bool hideInterestBreakdown;
  final bool showStatusColumn;
  final VoidCallback? onCurrentInstallmentTap;

  static const double _rowPaddingH = 14;
  static const double _rowPaddingV = 12;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Text(
        'Sin cuotas planificadas.',
        style: AppDesignTextStyles.regularInter13(
          AppDesignColors.onSurfaceVariant,
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _headerRow(),
          ...rows.asMap().entries.map((entry) {
            final row = entry.value;
            final isLast = entry.key == rows.length - 1;
            return _dataRow(row: row, showDivider: !isLast);
          }),
        ],
      ),
    );
  }

  Widget _headerRow() {
    final style = AppDesignTextStyles.semiboldInter11(
      AppDesignColors.onSurfaceVariant,
    ).copyWith(letterSpacing: 0.5);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _rowPaddingH,
        vertical: 10,
      ),
      color: AppDesignColors.surfaceContainerLow,
      child: Row(
        children: [
          SizedBox(width: 52, child: Text('CUOTA', style: style)),
          Expanded(child: Text('VENCE', style: style)),
          if (showStatusColumn) ...[
            SizedBox(width: 88, child: Text('ESTADO', style: style)),
            SizedBox(
              width: 100,
              child: Text(
                'MONTO',
                style: style,
                textAlign: TextAlign.right,
              ),
            ),
          ] else
            SizedBox(
              width: 100,
              child: Text(
                'MONTO',
                style: style,
                textAlign: TextAlign.right,
              ),
            ),
        ],
      ),
    );
  }

  Widget _dataRow({
    required DailyLoanInstallmentRowView row,
    required bool showDivider,
  }) {
    final installment = row.installment;
    final isCurrent = row.isCurrent;
    final isPaid = row.status == DailyLoanInstallmentRowStatus.paid;
    final isPartial = !isPaid &&
        row.paidOnInstallmentCop > 0 &&
        row.remainingOnInstallmentCop > 0;
    final rowColor = isPaid
        ? AppDesignColors.successSurface
        : isCurrent
        ? AppDesignColors.primaryExtraLight
        : AppDesignColors.surface;
    final accentColor = isPaid
        ? AppDesignColors.onSuccess
        : isCurrent
        ? AppDesignColors.primary
        : null;
    final canPayCurrent = isCurrent &&
        onCurrentInstallmentTap != null &&
        row.status != DailyLoanInstallmentRowStatus.paid;

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Text(
            '${installment.installmentNumber}',
            style: AppDesignTextStyles.semiboldInter14(accentColor),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDayMonthAbbrYearEs(installment.dueDate),
                style: isPaid
                    ? AppDesignTextStyles.regularInter14(
                        AppDesignColors.onSuccess,
                      )
                    : AppDesignTextStyles.regularInter14(),
              ),
              if (isPartial) ...[
                const SizedBox(height: 4),
                Text(
                  'Pagado ${row.paidOnInstallmentCop.toCOP} · '
                  'Falta ${row.remainingOnInstallmentCop.toCOP}',
                  style: AppDesignTextStyles.semiboldInter12(
                    isCurrent
                        ? AppDesignColors.primary
                        : AppDesignColors.warning,
                  ),
                ),
              ],
              if (!hideInterestBreakdown && !installment.isEstimated) ...[
                const SizedBox(height: 4),
                Text(
                  'Capital ${installment.capitalCop.toCOP} · '
                  'Interés ${installment.interestCop.toCOP}',
                  style: AppDesignTextStyles.regularInter12(
                    isPaid
                        ? AppDesignColors.onSuccess.withValues(alpha: 0.75)
                        : AppDesignColors.onSurfaceMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (showStatusColumn)
          SizedBox(
            width: 88,
            child: _statusBadge(row, isCurrent, isPartial),
          ),
        SizedBox(
          width: 100,
          child: Text(
            installment.totalCop.toCOP,
            style: AppDesignTextStyles.boldInter14(
              isPaid
                  ? AppDesignColors.success
                  : AppDesignColors.primary,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );

    final rowShell = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: _rowPaddingH,
        vertical: _rowPaddingV,
      ),
      decoration: BoxDecoration(
        color: rowColor,
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: AppDesignColors.divider),
              )
            : null,
      ),
      child: content,
    );

    if (!canPayCurrent) return rowShell;

    return Material(
      color: rowColor,
      child: InkWell(
        onTap: onCurrentInstallmentTap,
        child: rowShell,
      ),
    );
  }

  Widget _statusBadge(
    DailyLoanInstallmentRowView row,
    bool isCurrent,
    bool isPartial,
  ) {
    if (isPartial) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: isCurrent
              ? AppDesignColors.primarySurface
              : AppDesignColors.warningSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'PARCIAL',
          style: AppDesignTextStyles.semiboldInter11(
            isCurrent ? AppDesignColors.primary : AppDesignColors.warning,
          ),
        ),
      );
    }

    return switch (row.status) {
      DailyLoanInstallmentRowStatus.paid => const DailyLoanStatusChip(
        status: DailyLoanStatus.paid,
        compact: true,
      ),
      DailyLoanInstallmentRowStatus.due => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: isCurrent
              ? AppDesignColors.primarySurface
              : AppDesignColors.warningSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isCurrent ? 'VIGENTE' : 'VENCE',
          style: AppDesignTextStyles.semiboldInter11(
            isCurrent ? AppDesignColors.primary : AppDesignColors.warning,
          ),
        ),
      ),
      DailyLoanInstallmentRowStatus.upcoming => Text(
        'Pendiente',
        style: AppDesignTextStyles.regularInter12(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
    };
  }
}
