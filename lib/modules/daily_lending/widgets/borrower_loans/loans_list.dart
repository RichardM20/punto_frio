import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/borrower_loans_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_loans/loans_empty_state.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_loans/loan_list_item_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_loan_status_chip.dart';

/// Historial de préstamos del deudor: tarjetas (mobile) o tabla (web).
class LoansList extends GetView<BorrowerLoansController> {
  const LoansList({
    super.key,
    required this.compact,
    this.onCreateLoan,
  });

  final bool compact;
  final VoidCallback? onCreateLoan;

  @override
  Widget build(BuildContext context) {
    if (controller.loans.isEmpty) {
      return BorrowerLoansEmptyState(
        compact: compact,
        onCreateLoan: onCreateLoan,
      );
    }

    if (compact) {
      return ListView.separated(
        itemCount: controller.loans.length,
        separatorBuilder: (_, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final loan = controller.loans[index];
          return LoanListItemCard(
            loan: loan,
            onTap: () => Get.toNamed(Routes.dailyLoanDetailPath(loan.id)),
          );
        },
      );
    }

    return DailyLendingSurfaceCard(
      title: 'Historial de préstamos',
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            AppDesignColors.surfaceContainerLow,
          ),
          headingTextStyle: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSurfaceVariant,
          ).copyWith(letterSpacing: 0.4),
          columns: const [
            DataColumn(label: Text('CAPITAL')),
            DataColumn(label: Text('INTERÉS %')),
            DataColumn(label: Text('MODO')),
            DataColumn(label: Text('ESTADO')),
            DataColumn(label: Text('PENDIENTE')),
          ],
          rows: controller.loans.map((loan) {
            return DataRow(
              onSelectChanged: (_) =>
                  Get.toNamed(Routes.dailyLoanDetailPath(loan.id)),
              cells: [
                DataCell(Text(loan.principalCop.toCOP)),
                DataCell(Text('${loan.interestRatePercent.toStringAsFixed(0)}%')),
                DataCell(
                  Text(
                    loan.interestMode == DailyLoanInterestMode.fixed
                        ? 'Fijo'
                        : 'Variable',
                  ),
                ),
                DataCell(DailyLoanStatusChip(status: loan.status, compact: true)),
                DataCell(
                  Text(
                    loan.remainingAmountCop.toCOP,
                    style: AppDesignTextStyles.boldInter14(
                      loan.isActive
                          ? AppDesignColors.primary
                          : AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
