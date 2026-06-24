import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/sheet_register_loan_payment_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/modal_register_loan_payment_web.dart';

/// Abre sheet (mobile) o modal (web) para registrar abono.
void openRegisterLoanPayment() {
  if (kIsWeb) {
    Get.dialog<void>(
      const Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ModalRegisterLoanPaymentWeb(),
      ),
      barrierDismissible: true,
    );
    return;
  }

  Get.bottomSheet<void>(
    const SheetRegisterLoanPaymentMobile(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

@Deprecated('Use openRegisterLoanPayment')
void openRegisterLoanPaymentSheet() => openRegisterLoanPayment();
