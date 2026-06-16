import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado compartido del wizard de cierre (pasos 1–3).
class CloseCashShiftWizardController extends GetxController {
  CloseCashShiftWizardController({required this.ledger});

  final CashShiftLedgerSummary ledger;
  final RxBool confirmed = false.obs;
  final notesController = TextEditingController();

  late final Map<String, TextEditingController> countedControllers;

  @override
  void onInit() {
    super.onInit();
    countedControllers = {
      for (final account in ledger.accountLedgers)
        account.accountId: TextEditingController(
          text: account.expectedClosingCop.toString(),
        ),
    };
  }

  @override
  void onClose() {
    for (final c in countedControllers.values) {
      c.dispose();
    }
    notesController.dispose();
    super.onClose();
  }

  int expectedFor(String accountId) =>
      ledger.expectedClosingByAccountId[accountId] ?? 0;

  int countedFor(String accountId) =>
      extractNumbersOnly(countedControllers[accountId]?.text ?? '') ?? 0;

  int varianceFor(String accountId) =>
      countedFor(accountId) - expectedFor(accountId);

  int get totalExpectedCop => ledger.totalExpectedClosingCop;

  int get totalCountedCop => ledger.accountLedgers.fold<int>(
    0,
    (sum, a) => sum + countedFor(a.accountId),
  );

  int get totalVarianceCop => totalCountedCop - totalExpectedCop;

  bool get variancesRequireNotes =>
      cashShiftVariancesRequireNotes(varianceMap());

  String? get notesText {
    final note = notesController.text.trim();
    return note.isEmpty ? null : note;
  }

  Map<String, int> varianceMap() => {
    for (final account in ledger.accountLedgers)
      account.accountId: varianceFor(account.accountId),
  };

  Map<String, int> countedClosingMap() => {
    for (final account in ledger.accountLedgers)
      account.accountId: countedFor(account.accountId),
  };

  bool validateStep2() {
    for (final account in ledger.accountLedgers) {
      if (countedFor(account.accountId) < 0) {
        CustomSnackbar.showFailure(
          const ValidationFailure('El efectivo contado no puede ser negativo.'),
        );
        return false;
      }
    }
    if (variancesRequireNotes && (notesText == null || notesText!.isEmpty)) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica una nota explicando la diferencia de caja.',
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
}
