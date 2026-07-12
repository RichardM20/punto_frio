import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/confirm_settle_loan_balance.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/register_loan_payment_intent.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/register_loan/register_loan_payment_form.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Bottom sheet mobile para registrar abono.
class SheetRegisterLoanPaymentMobile extends StatefulWidget {
  const SheetRegisterLoanPaymentMobile({
    super.key,
    this.intent = RegisterLoanPaymentIntent.installment,
  });

  final RegisterLoanPaymentIntent intent;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.intent == RegisterLoanPaymentIntent.installment) {
        _prefillInstallmentAmount();
      }
    });
  }

  void _prefillInstallmentAmount() {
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

  Future<void> _submit({bool settleFullBalance = false}) async {
    final amount = settleFullBalance
        ? (controller.loan.value?.remainingAmountCop ?? 0)
        : (extractNumbersOnly(_amountC.text) ?? 0);
    await _registerPaymentAmount(amount, settleFullBalance: settleFullBalance);
  }

  Future<void> _payInstallment() async {
    final due = controller.currentInstallmentDue;
    if (due == null || due.amountDueCop <= 0) return;
    _amountC.text = due.amountDueCop.toString();
    await _registerPaymentAmount(due.amountDueCop);
  }

  Future<void> _confirmAndSettleBalance() async {
    final pending = controller.loan.value?.remainingAmountCop ?? 0;
    if (pending <= 0) return;
    if (widget.intent == RegisterLoanPaymentIntent.installment) {
      final confirmed = await confirmSettleLoanBalance(
        remainingAmountCop: pending,
      );
      if (!confirmed) return;
    }
    await _submit(settleFullBalance: true);
  }

  Future<void> _registerPaymentAmount(
    int amountCop, {
    bool settleFullBalance = false,
  }) async {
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
      final ok = await controller.registerPayment(
        RegisterDailyLoanPaymentParams(
          loanId: controller.loanId,
          amountCop: amountCop,
          split: split,
          shiftId: activeCashShiftIdOrNull(),
        ),
        settleFullBalance: settleFullBalance,
      );
      if (ok) {
        Get.back<void>();
        CustomSnackbar.showSuccess(
          title: 'Listo',
          message: settleFullBalance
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
      title: widget.intent == RegisterLoanPaymentIntent.settleLoan
          ? 'Pagar préstamo'
          : 'Pagar cuota',
      body: RegisterLoanPaymentForm(
        controller: controller,
        amountController: _amountC,
        paymentMethod: _paymentMethod,
        selectedAccount: _selectedAccount,
        onSelectAccount: (a) => _selectedAccount.value = a,
        intent: widget.intent,
      ),
      footer: RegisterLoanPaymentFooter(
        controller: controller,
        isLoading: controller.isSubmitting,
        onPayInstallment: _payInstallment,
        onSettleBalance: _confirmAndSettleBalance,
        onSubmit: _submit,
        intent: widget.intent,
      ),
    );
  }
}
