import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/register_loan/register_loan_payment_form.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Bottom sheet mobile para registrar abono.
class SheetRegisterLoanPaymentMobile extends StatefulWidget {
  const SheetRegisterLoanPaymentMobile({
    super.key,
    this.prefillFullBalance = false,
  });

  /// Si es `true`, prellena el campo con el saldo total pendiente.
  final bool prefillFullBalance;

  @override
  State<SheetRegisterLoanPaymentMobile> createState() =>
      _SheetRegisterLoanPaymentMobileState();
}

class _SheetRegisterLoanPaymentMobileState
    extends State<SheetRegisterLoanPaymentMobile> {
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefillAmount());
  }

  void _prefillAmount() {
    if (widget.prefillFullBalance) {
      final pending = controller.loan.value?.remainingAmountCop ?? 0;
      if (pending > 0) _amountC.text = pending.toString();
      return;
    }
    final due = controller.currentInstallmentDue;
    if (due != null && due.amountDueCop > 0) {
      _amountC.text = due.amountDueCop.toString();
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

  Future<void> _registerPaymentAmount(int amountCop) async {
    final acc = _selectedAccount.value;
    if (acc == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona una cuenta.'),
      );
      return;
    }
    try {
      final split = PaymentSplit.fromAccount(
        account: acc,
        amountCop: amountCop,
      );
      validatePaymentSplitsForActiveShiftRouting(
        splits: [split],
        operation: CashShiftRoutingOperation.inboundCollection,
        catalog: FinancialAccountsController.to.accounts,
      );
      final pending = controller.loan.value?.remainingAmountCop ?? 0;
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
        CustomSnackbar.showSuccess(
          title: 'Listo',
          message: amountCop >= pending && pending > 0
              ? 'Préstamo liquidado'
              : 'Abono registrado',
        );
      }
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.75;
    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: widget.prefillFullBalance ? 'Pagar préstamo' : 'Pagar cuota',
      body: RegisterLoanPaymentForm(
        controller: controller,
        amountController: _amountC,
        paymentMethod: _paymentMethod,
        selectedAccount: _selectedAccount,
        onSelectAccount: (a) => _selectedAccount.value = a,
      ),
      footer: RegisterLoanPaymentFooter(
        controller: controller,
        isLoading: controller.isSubmitting,
        onSubmit: _submit,
      ),
    );
  }
}
