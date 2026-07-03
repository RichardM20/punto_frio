import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado compartido del wizard de cierre (pasos 1–3 o 1–4 con banco).
class CloseCashShiftWizardController extends GetxController {
  static const closeWizardTag = 'close_cash_shift_wizard';

  static CloseCashShiftWizardController get to =>
      Get.find<CloseCashShiftWizardController>(tag: closeWizardTag);

  CloseCashShiftWizardController({
    required this.ledger,
    required this.shift,
    required Set<String> cashAccountIds,
    required Map<String, String> accountNames,
  }) : _cashAccountIds = cashAccountIds,
       _accountNames = accountNames;

  final CashShiftLedgerSummary ledger;
  final CashShiftModel shift;
  final Set<String> _cashAccountIds;
  final Map<String, String> _accountNames;

  final RxInt currentStep = 1.obs;
  final RxBool confirmed = false.obs;
  final RxBool isClosing = false.obs;
  final notesController = TextEditingController();
  late final TextEditingController? bankClosingController;

  bool get hasBankReconciliation {
    final bankId = shift.bankOperatingAccountId?.trim() ?? '';
    return bankId.isNotEmpty;
  }

  int get stepCount => hasBankReconciliation ? 4 : 3;

  int get confirmationStep => stepCount;

  List<String> get stepTitles {
    if (hasBankReconciliation) {
      return ['Resumen', 'Arqueo', 'Conciliación banco', 'Confirmación'];
    }
    return ['Resumen', 'Arqueo', 'Confirmación'];
  }

  /// Cuentas de efectivo con arqueo físico (menores abiertas en el turno; no caja mayor).
  List<CashShiftAccountLedger> get arqueoAccountLedgers =>
      ledger.accountLedgers
          .where((account) => _cashAccountIds.contains(account.accountId))
          .toList();

  String get stepSubtitle =>
      'Paso ${currentStep.value} de $stepCount · ${stepTitles[currentStep.value - 1]}';

  String get bankAccountName {
    final bankId = shift.bankOperatingAccountId?.trim() ?? '';
    if (bankId.isEmpty) return 'Cuenta bancaria';
    return _accountNames[bankId] ?? 'Cuenta bancaria';
  }

  int get bankOpeningBalanceCop => shift.bankOpeningBalanceCop ?? 0;

  int get bankExpectedClosingCop {
    final bankId = shift.bankOperatingAccountId?.trim() ?? '';
    if (bankId.isEmpty) return 0;
    return ledger.expectedClosingByAccountId[bankId] ?? 0;
  }

  late final Map<String, TextEditingController> countedControllers;

  @override
  void onInit() {
    super.onInit();
    countedControllers = {
      for (final account in arqueoAccountLedgers)
        account.accountId: TextEditingController(
          text: account.expectedClosingCop.toString(),
        ),
    };
    if (hasBankReconciliation) {
      bankClosingController = TextEditingController(
        text: bankExpectedClosingCop.toString(),
      );
    } else {
      bankClosingController = null;
    }
  }

  @override
  void onClose() {
    for (final c in countedControllers.values) {
      c.dispose();
    }
    bankClosingController?.dispose();
    notesController.dispose();
    super.onClose();
  }

  int expectedFor(String accountId) =>
      ledger.expectedClosingByAccountId[accountId] ?? 0;

  int countedFor(String accountId) =>
      extractNumbersOnly(countedControllers[accountId]?.text ?? '') ?? 0;

  int varianceFor(String accountId) =>
      countedFor(accountId) - expectedFor(accountId);

  int get totalExpectedCop => arqueoAccountLedgers.fold<int>(
    0,
    (sum, account) => sum + expectedFor(account.accountId),
  );

  int get totalCountedCop => arqueoAccountLedgers.fold<int>(
    0,
    (sum, account) => sum + countedFor(account.accountId),
  );

  int get totalVarianceCop => totalCountedCop - totalExpectedCop;

  int get bankClosingBalanceCop =>
      extractNumbersOnly(bankClosingController?.text ?? '') ??
      bankExpectedClosingCop;

  int get bankVarianceCop => bankClosingBalanceCop - bankExpectedClosingCop;

  bool get cashVariancesRequireNotes => totalVarianceCop != 0;

  bool get bankVariancesRequireNotes => hasBankReconciliation && bankVarianceCop != 0;

  bool get variancesRequireNotes =>
      cashVariancesRequireNotes || bankVariancesRequireNotes;

  String? get notesText {
    final note = notesController.text.trim();
    return note.isEmpty ? null : note;
  }

  Map<String, int> varianceMap() => {
    for (final account in arqueoAccountLedgers)
      account.accountId: varianceFor(account.accountId),
  };

  Map<String, int> countedClosingMap() {
    final cashCounted = {
      for (final account in arqueoAccountLedgers)
        account.accountId: countedFor(account.accountId),
    };
    final ledgerMirrored = <String>{};
    if (hasBankReconciliation) {
      final bankId = shift.bankOperatingAccountId?.trim() ?? '';
      if (bankId.isNotEmpty) ledgerMirrored.add(bankId);
    }
    return buildCashShiftCountedClosing(
      cashCountedByAccountId: cashCounted,
      expectedClosingByAccountId: ledger.expectedClosingByAccountId,
      cashAccountIds: _cashAccountIds,
      ledgerMirroredAccountIds: ledgerMirrored,
    );
  }

  bool validateStep2() {
    for (final account in arqueoAccountLedgers) {
      if (countedFor(account.accountId) < 0) {
        CustomSnackbar.showFailure(
          const ValidationFailure('El efectivo contado no puede ser negativo.'),
        );
        return false;
      }
    }
    if (cashVariancesRequireNotes && (notesText == null || notesText!.isEmpty)) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica una nota explicando la diferencia de caja.',
        ),
      );
      return false;
    }
    return true;
  }

  bool validateBankReconciliation() {
    if (!hasBankReconciliation) return true;
    if (bankClosingBalanceCop < 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'El saldo bancario de cierre no puede ser negativo.',
        ),
      );
      return false;
    }
    if (bankVariancesRequireNotes && (notesText == null || notesText!.isEmpty)) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica una nota explicando la diferencia bancaria.',
        ),
      );
      return false;
    }
    return true;
  }

  String varianceBadgeLabel(String accountId) {
    final variance = varianceFor(accountId);
    if (variance == 0) return 'Cuadrado';
    if (variance > 0) return 'Sobrante +${variance.toCOP}';
    return 'Faltante ${variance.toCOP}';
  }

  String get bankVarianceBadgeLabel {
    final variance = bankVarianceCop;
    if (variance == 0) return 'Cuadrado';
    if (variance > 0) return 'Sobrante +${variance.toCOP}';
    return 'Faltante ${variance.toCOP}';
  }
}
