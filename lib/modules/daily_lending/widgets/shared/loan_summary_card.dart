import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Resumen financiero de un préstamo.
class LoanSummaryCard extends StatelessWidget {
  const LoanSummaryCard({super.key, required this.loan});

  final DailyLoanModel loan;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppDesignColors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loan.borrowerName, style: AppDesignTextStyles.boldInter16()),
            const SizedBox(height: 8),
            _row('Capital', loan.principalCop.toCOP),
            _row('Interés', loan.totalInterestCop.toCOP),
            _row('Total', loan.totalDueCop.toCOP),
            _row('Pagado', loan.paidAmountCop.toCOP),
            _row('Pendiente', loan.remainingAmountCop.toCOP, bold: true),
            if (loan.interestMode == DailyLoanInterestMode.variable)
              _row('Interés devengado', loan.accruedInterestCop.toCOP),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = bold
        ? AppDesignTextStyles.boldInter14(AppDesignColors.primary)
        : AppDesignTextStyles.regularInter13();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
