import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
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
  });

  final LoanDetailController controller;
  final TextEditingController amountController;
  final Rx<AccountType> paymentMethod;
  final Rxn<FinancialAccountModel> selectedAccount;
  final void Function(FinancialAccountModel? account) onSelectAccount;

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
                if (due != null)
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
                          'Cuota sugerida #${due.installment.installmentNumber} por ${due.amountDueCop.toCOP}',
                          style: AppDesignTextStyles.semiboldInter15(
                            AppDesignColors.primary,
                          ),
                        ),
                        Text(
                          'Vence ${formatDayMonthAbbrYearEs(due.installment.dueDate)}',
                          style: AppDesignTextStyles.regularInter13(),
                        ),
                        Text(
                          'Puedes registrar un monto mayor o menor.',
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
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
          PriceInputField(
            controller: amountController,
            labelText: 'Monto del abono (COP)',
            showCurrencyPrefix: false,
          ),
        ],
      ),
    );
  }
}

/// Pie con acción principal del formulario de abono.
class RegisterLoanPaymentFooter extends StatelessWidget {
  const RegisterLoanPaymentFooter({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
  });

  final LoanDetailController controller;
  final RxBool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = isLoading.value;
      final pending = controller.loan.value?.remainingAmountCop ?? 0;

      return PrimaryButton(
        isLoading: loading,
        label: 'Pagar cuota',
        icon: Icons.payments_outlined,
        color: AppDesignColors.primary,
        onPressed: pending > 0 ? onSubmit : null,
      );
    });
  }
}
