import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

void openRegisterLoanPaymentSheet() {
  Get.bottomSheet<void>(
    const RegisterLoanPaymentSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

class RegisterLoanPaymentSheet extends StatefulWidget {
  const RegisterLoanPaymentSheet({super.key});

  @override
  State<RegisterLoanPaymentSheet> createState() =>
      _RegisterLoanPaymentSheetState();
}

class _RegisterLoanPaymentSheetState extends State<RegisterLoanPaymentSheet> {
  late final TextEditingController _amountC;
  late final Rx<AccountType> _paymentMethod;
  late final Rxn<FinancialAccountModel> _selectedAccount;
  final LoanDetailController controller = LoanDetailController.to;

  @override
  void initState() {
    super.initState();
    _amountC = TextEditingController();
    _paymentMethod = AccountType.cash.obs;
    _selectedAccount = Rxn<FinancialAccountModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSelectAccount());
  }

  void _autoSelectAccount() {
    final catalog = FinancialAccountsController.to.accounts;
    final filtered = filterAccountsForCashShiftRouting(
      accounts: catalog,
      method: _paymentMethod.value,
      operation: CashShiftRoutingOperation.inboundCollection,
    );
    if (filtered.length == 1) {
      _selectedAccount.value = filtered.first;
    }
  }

  @override
  void dispose() {
    _amountC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = extractNumbersOnly(_amountC.text) ?? 0;
    await _registerPaymentAmount(amount);
  }

  Future<void> _payTotal() async {
    final loan = controller.loan.value;
    if (loan == null || loan.remainingAmountCop <= 0) return;
    await _registerPaymentAmount(loan.remainingAmountCop);
  }

  Future<void> _registerPaymentAmount(int amountCop) async {
    final acc = _selectedAccount.value;
    if (acc == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona una cuenta.'),
      );
      return;
    }
    if (amountCop <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica un monto válido.'),
      );
      return;
    }
    try {
      final split = PaymentSplit.fromAccount(account: acc, amountCop: amountCop);
      validatePaymentSplitsForActiveShiftRouting(
        splits: [split],
        operation: CashShiftRoutingOperation.inboundCollection,
        catalog: FinancialAccountsController.to.accounts,
      );
      final ok = await controller.registerPayment(
        RegisterDailyLoanPaymentParams(
          loanId: controller.loanId,
          amountCop: amountCop,
          split: split,
          shiftId: activeCashShiftIdOrNull(),
        ),
      );
      if (ok) {
        Get.back<void>();
        CustomSnackbar.showSuccess(title: 'Listo', message: 'Abono registrado');
      }
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Registrar abono',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Obx(() {
              final loan = controller.loan.value;
              if (loan == null) return const SizedBox.shrink();
              return Text(
                'Pendiente: ${loan.remainingAmountCop.toCOP}',
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.primary,
                ),
              );
            }),
            PaymentMethodAccountSelector(
              paymentMethod: _paymentMethod,
              selectedAccount: _selectedAccount,
              onSelectAccount: (a) => _selectedAccount.value = a,
              accountDropdownLabel: 'Cuenta de ingreso',
              routingOperation: CashShiftRoutingOperation.inboundCollection,
            ),
            PriceInputField(
              controller: _amountC,
              labelText: 'Monto (COP)',
              showCurrencyPrefix: false,
            ),
          ],
        ),
      ),
      footer: Obx(() {
        final loading = controller.isSubmitting.value;
        final pending = controller.loan.value?.remainingAmountCop ?? 0;
        return Row(
          children: [
            Expanded(
              child: OutlinedPrimaryButton(
                isLoading: loading,
                label: 'Pagar total',
                icon: Icons.payments_outlined,
                color: AppDesignColors.primary,
                onPressed: pending > 0 ? _payTotal : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                isLoading: loading,
                label: 'Registrar',
                icon: Icons.save,
                color: AppDesignColors.primary,
                onPressed: _submit,
              ),
            ),
          ],
        );
      }),
    );
  }
}
