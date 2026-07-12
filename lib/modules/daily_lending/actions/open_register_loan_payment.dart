import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/sheet_register_loan_payment_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/modal_register_loan_payment_web.dart';

/// Abre sheet/modal para registrar un abono libre (prellenado con la cuota sugerida).
Future<void> openRegisterLoanPayment() async {
  final controller = LoanDetailController.to;
  final loan = controller.loan.value;
  if (loan == null || !loan.isActive || loan.remainingAmountCop <= 0) return;

  _openRegisterLoanPaymentSheetOrModal(prefillFullBalance: false);
}

/// Abre sheet/modal para pagar el préstamo completo (prellenado con el saldo total).
Future<void> openSettleLoanPayment() async {
  final controller = LoanDetailController.to;
  final loan = controller.loan.value;
  if (loan == null || !loan.isActive || loan.remainingAmountCop <= 0) return;

  _openRegisterLoanPaymentSheetOrModal(prefillFullBalance: true);
}

void _openRegisterLoanPaymentSheetOrModal({required bool prefillFullBalance}) {
  if (PlatformLayout.usesWideLayoutForCurrentView) {
    Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ModalRegisterLoanPaymentWeb(prefillFullBalance: prefillFullBalance),
      ),
      barrierDismissible: true,
    );
    return;
  }

  Get.bottomSheet<void>(
    SheetRegisterLoanPaymentMobile(prefillFullBalance: prefillFullBalance),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

@Deprecated('Use openRegisterLoanPayment')
void openRegisterLoanPaymentSheet() => openRegisterLoanPayment();
