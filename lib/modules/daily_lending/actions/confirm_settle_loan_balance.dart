import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Confirma liquidación del saldo total pendiente del préstamo.
Future<bool> confirmSettleLoanBalance({required int remainingAmountCop}) async {
  if (remainingAmountCop <= 0) return false;

  final accepted = await Get.dialog<bool>(
    CustomAlertDialog(
      title: 'Liquidar saldo',
      cancelButtonLabel: 'Cancelar',
      saveButtonLabel: 'Aceptar',
      onCancel: () => Get.back(result: false),
      onSave: () => Get.back(result: true),
      content: Text(
        'Esta opción registra un pago por el saldo total pendiente '
        '(${remainingAmountCop.toCOP}) y cierra el préstamo de una vez.\n\n'
        'Úsala cuando el deudor pague todo lo que debe, no solo la cuota '
        'vigente.',
        style: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
    ),
    barrierDismissible: true,
  );

  return accepted == true;
}
