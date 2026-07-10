import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/register_loan_payment_intent.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/sheet_register_loan_payment_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/modal_register_loan_payment_web.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Abre sheet/modal de pago o registra la cuota directo si hay una sola cuenta.
Future<void> openRegisterLoanPayment() async {
  final controller = LoanDetailController.to;
  final loan = controller.loan.value;
  if (loan == null || !loan.isActive) return;

  final due = controller.currentInstallmentDue;
  if (due == null || due.amountDueCop <= 0) {
    _openRegisterLoanPaymentSheetOrModal(
      intent: RegisterLoanPaymentIntent.installment,
    );
    return;
  }

  final eligible = _eligibleInboundAccounts();

  if (eligible.length != 1) {
    _openRegisterLoanPaymentSheetOrModal(
      intent: RegisterLoanPaymentIntent.installment,
    );
    return;
  }

  final account = eligible.first;
  Get.dialog<void>(
    const CustomLoadingDialog(
      body: AsyncLoadingDialogContent(
        title: 'Registrando cuota…',
        subtitle: 'Guardando el pago en la cuenta.',
      ),
    ),
    barrierDismissible: false,
  );
  try {
    final split = PaymentSplit.fromAccount(
      account: account,
      amountCop: due.amountDueCop,
    );
    validatePaymentSplitsForActiveShiftRouting(
      splits: [split],
      operation: CashShiftRoutingOperation.inboundCollection,
      catalog: FinancialAccountsController.to.accounts,
    );
    final ok = await controller.registerPayment(
      RegisterDailyLoanPaymentParams(
        loanId: controller.loanId,
        amountCop: due.amountDueCop,
        split: split,
        shiftId: activeCashShiftIdOrNull(),
      ),
    );
    if (ok) {
      CustomSnackbar.showSuccess(
        title: 'Listo',
        message: 'Cuota registrada en ${account.name}.',
      );
    }
  } catch (e, stack) {
    CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
  } finally {
    if (Get.isDialogOpen == true) Get.back<void>();
  }
}

/// Abre sheet/modal para liquidar el saldo total o registra directo si hay una sola cuenta.
Future<void> openSettleLoanPayment() async {
  final controller = LoanDetailController.to;
  final loan = controller.loan.value;
  if (loan == null || !loan.isActive) return;

  final pending = loan.remainingAmountCop;
  if (pending <= 0) return;

  final eligible = _eligibleInboundAccounts();

  if (eligible.length != 1) {
    _openRegisterLoanPaymentSheetOrModal(
      intent: RegisterLoanPaymentIntent.settleLoan,
    );
    return;
  }

  final account = eligible.first;
  Get.dialog<void>(
    const CustomLoadingDialog(
      body: AsyncLoadingDialogContent(
        title: 'Liquidando préstamo…',
        subtitle: 'Registrando el pago total en la cuenta.',
      ),
    ),
    barrierDismissible: false,
  );
  try {
    final split = PaymentSplit.fromAccount(
      account: account,
      amountCop: pending,
    );
    validatePaymentSplitsForActiveShiftRouting(
      splits: [split],
      operation: CashShiftRoutingOperation.inboundCollection,
      catalog: FinancialAccountsController.to.accounts,
    );
    final ok = await controller.registerPayment(
      RegisterDailyLoanPaymentParams(
        loanId: controller.loanId,
        amountCop: pending,
        split: split,
        shiftId: activeCashShiftIdOrNull(),
      ),
      settleFullBalance: true,
    );
    if (ok) {
      CustomSnackbar.showSuccess(
        title: 'Listo',
        message: 'Préstamo liquidado en ${account.name}.',
      );
    }
  } catch (e, stack) {
    CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
  } finally {
    if (Get.isDialogOpen == true) Get.back<void>();
  }
}

List<FinancialAccountModel> _eligibleInboundAccounts() {
  return filterAllAccountsForCashShiftRouting(
    accounts: FinancialAccountsController.to.accounts,
    operation: CashShiftRoutingOperation.inboundCollection,
    routing: activeCashShiftRoutingContextOrNull(),
  );
}

void _openRegisterLoanPaymentSheetOrModal({
  required RegisterLoanPaymentIntent intent,
}) {
  if (PlatformLayout.usesWideLayoutForCurrentView) {
    Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ModalRegisterLoanPaymentWeb(intent: intent),
      ),
      barrierDismissible: true,
    );
    return;
  }

  Get.bottomSheet<void>(
    SheetRegisterLoanPaymentMobile(intent: intent),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

@Deprecated('Use openRegisterLoanPayment')
void openRegisterLoanPaymentSheet() => openRegisterLoanPayment();
