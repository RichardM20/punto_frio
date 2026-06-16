import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/sheet_close_shift_step1.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/sheet_close_shift_step2.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/sheet_close_shift_step3.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/sheet_open_sift_mobile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/sheet_shift_closed_mobile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/modal_close_shift_step1.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/modal_close_shift_step2.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/modal_close_shift_step3.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/modal_open_shift_web.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/modal_shift_closed_web.dart';

const _closeWizardTag = 'close_cash_shift_wizard';

/// Abre sheet/modal de apertura de turno según plataforma.
void openCashShiftOpenFlow() {
  if (kIsWeb) {
    Get.dialog<void>(const ModalOpenShiftWeb(), barrierDismissible: true);
    return;
  }
  openSheetOpenShiftMobile();
}

/// Inicia wizard de cierre (3 pasos) con ledger del turno abierto.
Future<void> startCashShiftCloseFlow() async {
  final ledger = await CashShiftController.to.loadLedgerForClose();
  if (ledger == null) return;

  _disposeCloseWizard();
  Get.put(
    CloseCashShiftWizardController(ledger: ledger),
    tag: _closeWizardTag,
  );

  if (kIsWeb) {
    await Get.dialog<void>(
      const ModalCloseShiftStep1(),
      barrierDismissible: false,
    );
    return;
  }
  openCashShiftSheet(const SheetCloseShiftStep1());
}

CloseCashShiftWizardController get closeCashShiftWizard =>
    Get.find<CloseCashShiftWizardController>(tag: _closeWizardTag);

void _disposeCloseWizard() {
  if (Get.isRegistered<CloseCashShiftWizardController>(tag: _closeWizardTag)) {
    Get.delete<CloseCashShiftWizardController>(tag: _closeWizardTag, force: true);
  }
}

/// Paso 1 → paso 2 del wizard.
void advanceCashShiftCloseToStep2() {
  Get.back<void>();
  if (kIsWeb) {
    Get.dialog<void>(const ModalCloseShiftStep2(), barrierDismissible: false);
    return;
  }
  openCashShiftSheet(const SheetCloseShiftStep2());
}

/// Paso 2 → paso 3 del wizard.
void advanceCashShiftCloseToStep3() {
  final wizard = closeCashShiftWizard;
  if (!wizard.validateStep2()) return;
  Get.back<void>();
  if (kIsWeb) {
    Get.dialog<void>(const ModalCloseShiftStep3(), barrierDismissible: false);
    return;
  }
  openCashShiftSheet(const SheetCloseShiftStep3());
}

/// Confirma cierre y muestra sheet/modal de éxito.
Future<void> confirmCashShiftClose() async {
  final wizard = closeCashShiftWizard;
  if (!wizard.confirmed.value) return;

  final ok = await CashShiftController.to.closeShift(
    countedClosing: wizard.countedClosingMap(),
    notes: wizard.notesText,
  );
  if (!ok) return;

  _disposeCloseWizard();
  Get.back<void>();
  if (kIsWeb) {
    await Get.dialog<void>(const ModalShiftClosedWeb(), barrierDismissible: true);
    return;
  }
  openSheetShiftClosedMobile();
}

/// Vuelve al paso anterior del wizard.
void popCashShiftCloseWizardStep() {
  Get.back<void>();
}
