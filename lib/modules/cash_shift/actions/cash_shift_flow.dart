import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_loading_dialog.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/open_cash_shift_report_preview.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/sheet_close_shift_wizard.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/sheet_cash_shift_movements_mobile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/sheet_open_shift_mobile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/sheet_shift_closed_mobile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/modal_close_shift_wizard.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/modal_cash_shift_movements_web.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/modal_open_shift_web.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/modal_shift_closed_web.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

const _closeWizardTag = 'close_cash_shift_wizard';

/// Muestra movimientos del turno abierto (ledger actual).
void openCashShiftMovementsFlow({CashShiftLedgerSummary? ledger}) {
  final summary = ledger ?? CashShiftController.to.openShiftLedger.value;
  if (kIsWeb) {
    Get.dialog<void>(
      ModalCashShiftMovementsWeb(ledger: summary),
      barrierDismissible: true,
    );
    return;
  }
  openSheetCashShiftMovementsMobile(ledger: summary);
}

/// Abre sheet/modal de apertura de turno según plataforma.
void openCashShiftOpenFlow() {
  final blocked = CashShiftController.to.openShiftBlockedMessage;
  if (blocked != null) {
    CustomSnackbar.showFailure(ValidationFailure(blocked));
    return;
  }
  if (kIsWeb) {
    Get.dialog<void>(const ModalOpenShiftWeb(), barrierDismissible: true);
    return;
  }
  openSheetOpenShiftMobile();
}

/// Inicia wizard de cierre (3 pasos) con ledger del turno abierto.
Future<void> startCashShiftCloseFlow() async {
  final shiftCtrl = CashShiftController.to;
  if (shiftCtrl.isLoadingLedger.value) return;

  Get.dialog<void>(
    const CustomLoadingDialog(
      body: AsyncLoadingDialogContent(
        title: 'Preparando cierre de caja',
        subtitle: 'Cargando movimientos del turno…',
      ),
    ),
    barrierDismissible: false,
  );
  var loadingShown = true;

  CashShiftLedgerSummary? ledger;
  try {
    ledger = await shiftCtrl.loadLedgerForClose();
  } finally {
    if (loadingShown) {
      dismissCashShiftBlockingLoadingDialog();
      loadingShown = false;
    }
  }

  if (ledger == null) return;

  _disposeCloseWizard();
  final shift = shiftCtrl.currentOpenShift.value;
  if (shift == null) return;
  final Set<String> cashAccountIds;
  if (shift.usesOperatingOpenings) {
    cashAccountIds = shift.operatingCashAccountIds;
  } else {
    cashAccountIds = {
      for (final account in FinancialAccountsController.to.accounts)
        if (account.accountType == AccountType.cash) account.id,
    };
  }
  Get.put(
    CloseCashShiftWizardController(
      ledger: ledger,
      shift: shift,
      cashAccountIds: cashAccountIds,
      accountNames: shiftCtrl.accountNamesById(),
    ),
    tag: _closeWizardTag,
  );

  if (kIsWeb) {
    await Get.dialog<void>(
      const ModalCloseShiftWizard(),
      barrierDismissible: false,
    );
    return;
  }
  openCashShiftSheet(const SheetCloseShiftWizard());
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
  closeCashShiftWizard.currentStep.value = 2;
}

/// Paso 2 → paso 3 (conciliación banco o confirmación).
void advanceCashShiftCloseToStep3() {
  final wizard = closeCashShiftWizard;
  if (!wizard.validateStep2()) return;
  wizard.currentStep.value = 3;
}

/// Paso 3 (banco) → paso 4 confirmación.
void advanceCashShiftCloseToConfirmation() {
  final wizard = closeCashShiftWizard;
  if (!wizard.validateBankReconciliation()) return;
  wizard.currentStep.value = wizard.confirmationStep;
}

/// Confirma cierre y muestra sheet/modal de éxito con Reporte Z.
Future<void> confirmCashShiftClose() async {
  final wizard = closeCashShiftWizard;
  if (!wizard.confirmed.value || wizard.isClosing.value) return;

  final shiftBeforeClose = CashShiftController.to.currentOpenShift.value;
  if (shiftBeforeClose == null) return;

  final ledger = wizard.ledger;
  final countedClosing = wizard.countedClosingMap();
  final expectedClosing = ledger.expectedClosingByAccountId;
  final variances = computeCashShiftVariances(
    expectedClosing: expectedClosing,
    countedClosing: countedClosing,
  );
  final notes = wizard.notesText;
  final closedAt = DateTime.now();

  wizard.isClosing.value = true;
  showCashShiftBlockingLoadingDialog(
    title: 'Cerrando caja',
    subtitle: 'Guardando arqueo y generando reporte…',
  );
  var loadingShown = true;

  final bankExpected = wizard.hasBankReconciliation
      ? wizard.bankExpectedClosingCop
      : null;
  final bankClosing = wizard.hasBankReconciliation
      ? wizard.bankClosingBalanceCop
      : null;
  final bankVariance = wizard.hasBankReconciliation
      ? wizard.bankVarianceCop
      : null;

  var ok = false;
  CashShiftReportData? report;
  try {
    ok = await CashShiftController.to.closeShift(
      countedClosing: countedClosing,
      notes: notes,
      bankExpectedClosingCop: bankExpected,
      bankClosingBalanceCop: bankClosing,
      bankVarianceCop: bankVariance,
    );
    if (ok) {
      report = await CashShiftController.to.buildReportFromCloseSnapshot(
        shiftBeforeClose: shiftBeforeClose,
        ledger: ledger,
        expectedClosing: expectedClosing,
        countedClosing: countedClosing,
        variances: variances,
        notes: notes,
        closedAt: closedAt,
        bankClosingBalanceCop: bankClosing,
        bankVarianceCop: bankVariance,
      );
    }
  } finally {
    wizard.isClosing.value = false;
    if (loadingShown) {
      dismissCashShiftBlockingLoadingDialog();
      loadingShown = false;
    }
  }

  if (!ok || report == null) return;

  _disposeCloseWizard();
  Get.back<void>();
  if (kIsWeb) {
    await Get.dialog<void>(
      ModalShiftClosedWeb(report: report),
      barrierDismissible: true,
    );
    return;
  }
  openSheetShiftClosedMobile(report: report);
}

/// Navega al historial de arqueos en [CashShiftPage].
void openCashShiftArqueoHistoryFlow() {
  Get.back<void>();
  if (Get.currentRoute != Routes.CASH_SHIFT) {
    Get.toNamed(Routes.CASH_SHIFT);
  }
}

/// Abre el Reporte Z de un turno ya cerrado desde el historial.
Future<void> openClosedShiftReportFlow(CashShiftModel shift) async {
  showCashShiftBlockingLoadingDialog(
    title: 'Cargando reporte',
    subtitle: 'Preparando el arqueo del turno…',
  );
  var loadingShown = true;

  CashShiftReportData? report;
  try {
    report = await CashShiftController.to.buildClosedShiftReport(shift);
  } finally {
    if (loadingShown) {
      dismissCashShiftBlockingLoadingDialog();
      loadingShown = false;
    }
  }
  if (report == null) return;
  openCashShiftReportPreview(report);
}

/// Vuelve al paso anterior del wizard.
void popCashShiftCloseWizardStep() {
  final wizard = closeCashShiftWizard;
  if (wizard.currentStep.value > 1) {
    wizard.currentStep.value--;
  }
}

/// Cancela el wizard y libera el controller compartido.
void cancelCashShiftCloseFlow() {
  _disposeCloseWizard();
  Get.back<void>();
}
