import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/register_debtor_full_payment_sheet.dart';

/// Abre la hoja para liquidar todos los fiados abiertos visibles del deudor.
void openRegisterDebtorFullPaymentSheet({
  required List<DebtModel> openDebts,
  required int totalAmountCop,
}) {
  Get.bottomSheet<void>(
    RegisterDebtorFullPaymentSheet(
      openDebts: openDebts,
      totalAmountCop: totalAmountCop,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}
