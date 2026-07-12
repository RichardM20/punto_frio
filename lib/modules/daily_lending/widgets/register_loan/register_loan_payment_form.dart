import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/register_loan_payment_intent.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';

/// Campos compartidos del formulario de abono (mobile sheet y modal web).
class RegisterLoanPaymentForm extends StatelessWidget {
  const RegisterLoanPaymentForm({
    super.key,
    required this.controller,
    required this.amountController,
    required this.paymentMethod,
    required this.selectedAccount,
    required this.onSelectAccount,
    this.intent = RegisterLoanPaymentIntent.installment,
  });

  final LoanDetailController controller;
  final TextEditingController amountController;
  final Rx<AccountType> paymentMethod;
  final Rxn<FinancialAccountModel> selectedAccount;
  final void Function(FinancialAccountModel? account) onSelectAccount;
  final RegisterLoanPaymentIntent intent;

  bool get _isSettleLoan => intent == RegisterLoanPaymentIntent.settleLoan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Obx(() {
            final loan = controller.loan.value;
            final due = controller.currentInstallmentDue;
            if (loan == null) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (!_isSettleLoan && due != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppDesignColors.primaryExtraLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppDesignColors.primarySurface),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          'Cuota vigente #${due.installment.installmentNumber} por ${due.amountDueCop.toCOP}',
                          style: AppDesignTextStyles.semiboldInter15(
                            AppDesignColors.primary,
                          ),
                        ),
                        Text(
                          'Vence ${formatDayMonthAbbrYearEs(due.installment.dueDate)}',
                          style: AppDesignTextStyles.regularInter13(),
                        ),
                      ],
                    ),
                  ),
                if (_isSettleLoan)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppDesignColors.primaryExtraLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppDesignColors.primarySurface),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          'Total a pagar',
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          loan.remainingAmountCop.toCOP,
                          style: AppDesignTextStyles.extraBoldManrope22(
                            AppDesignColors.primary,
                          ),
                        ),
                        Text(
                          'Se liquidará el saldo pendiente del préstamo.',
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    'Saldo pendiente: ${loan.remainingAmountCop.toCOP}',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.success,
                    ),
                  ),
              ],
            );
          }),
          PaymentMethodAccountSelector(
            paymentMethod: paymentMethod,
            selectedAccount: selectedAccount,
            onSelectAccount: onSelectAccount,
            accountDropdownLabel: 'Cuenta de ingreso',
            routingOperation: CashShiftRoutingOperation.inboundCollection,
          ),
          if (!_isSettleLoan)
            PriceInputField(
              controller: amountController,
              labelText: 'Monto de la cuota (COP)',
              showCurrencyPrefix: false,
            ),
        ],
      ),
    );
  }
}

/// Pie con acciones del formulario de abono.
class RegisterLoanPaymentFooter extends StatelessWidget {
  const RegisterLoanPaymentFooter({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onPayInstallment,
    required this.onSettleBalance,
    required this.onSubmit,
    this.intent = RegisterLoanPaymentIntent.installment,
  });

  final LoanDetailController controller;
  final RxBool isLoading;
  final VoidCallback onPayInstallment;
  final VoidCallback onSettleBalance;
  final VoidCallback onSubmit;
  final RegisterLoanPaymentIntent intent;

  bool get _isSettleLoan => intent == RegisterLoanPaymentIntent.settleLoan;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = isLoading.value;
      final loan = controller.loan.value;
      final due = controller.currentInstallmentDue;
      final pending = loan?.remainingAmountCop ?? 0;
      final canPayInstallment =
          pending > 0 && due != null && due.amountDueCop > 0;
      final canSettle =
          pending > 0 && (due == null || pending > due.amountDueCop);

      if (_isSettleLoan) {
        return PrimaryButton(
          isLoading: loading,
          label: 'Pagar préstamo',
          icon: Icons.account_balance_wallet_outlined,
          color: AppDesignColors.primary,
          onPressed: pending > 0 ? onSettleBalance : null,
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              if (canSettle)
                Expanded(
                  child: OutlinedPrimaryButton(
                    isLoading: loading,
                    label: 'Liquidar saldo',
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppDesignColors.primary,
                    onPressed: onSettleBalance,
                  ),
                ),
              if (canSettle) const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  isLoading: loading,
                  label: canPayInstallment ? 'Pagar cuota' : 'Registrar',
                  icon: Icons.payments_outlined,
                  color: AppDesignColors.primary,
                  onPressed: canPayInstallment ? onPayInstallment : onSubmit,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}
