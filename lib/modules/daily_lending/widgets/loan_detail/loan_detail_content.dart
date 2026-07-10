import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/open_register_loan_payment.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_borrower_sidebar_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_installments_section.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_loading_view.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_payments_section.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_summary_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_section_header.dart';

/// Contenido compartido del detalle de préstamo (mobile compacto / web ancho).
class LoanDetailContent extends GetView<LoanDetailController> {
  const LoanDetailContent({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) {
        return LoanDetailLoadingView(compact: compact);
      }
      final loan = controller.loan.value;
      if (loan == null) {
        return const Center(child: Text('Préstamo no encontrado'));
      }

      final summary = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact && controller.borrower.value != null)
            LoanDetailBorrowerSidebarCard(borrower: controller.borrower.value!),
          if (!compact && controller.borrower.value != null)
            const SizedBox(height: 16),
          LoanSummaryCard(loan: loan, compact: compact),
          const SizedBox(height: 16),
          if (loan.isActive && loan.remainingAmountCop > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: OutlinedPrimaryButton(
                      height: 45,
                      label: 'Pagar cuota',
                      icon: Icons.payments_outlined,
                      color: AppDesignColors.primary,
                      isLoading: controller.isSubmitting.value,
                      onPressed: controller.isSubmitting.value
                          ? null
                          : openRegisterLoanPayment,
                    ),
                  ),
                  Expanded(
                    child: PrimaryButton(
                      height: 45,
                      label: 'Pagar préstamo',
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppDesignColors.primary,
                      isLoading: controller.isSubmitting.value,
                      onPressed: controller.isSubmitting.value
                          ? null
                          : openSettleLoanPayment,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );

      final details = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DailyLendingSectionHeader(title: 'Plan de cuotas'),
          LoanDetailInstallmentsSection(
            installments: controller.installments.toList(),
            loan: loan,
            compact: compact,
          ),
          const SizedBox(height: 16),
          const DailyLendingSectionHeader(title: 'Historial de abonos'),
          LoanDetailPaymentsSection(
            payments: controller.payments.toList(),
            compact: compact,
          ),
        ],
      );

      return RefreshIndicator(
        onRefresh: () => controller.refreshDetails(showLoadingOverlay: false),
        child: compact
            ? ListView(
                padding: const EdgeInsets.only(bottom: 24),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [summary, const SizedBox(height: 16), details],
              )
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 320, child: summary),
                    const SizedBox(width: 24),
                    Expanded(child: details),
                  ],
                ),
              ),
      );
    });
  }
}
