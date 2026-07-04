import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../../financial/controllers/financial_accounts_controller.dart';

/// Formulario de ingreso de saldo a una cuenta (efectivo retirado, aporte, etc.).
///
/// Persistencia vía [FinancialRepository.creditAccountBalance] → transacción en
/// [FinancialFirestoreService.creditAccountBalance] (saldos + `account_balance_credits`).
class AccountBalanceCreditController extends GetxController {
  static AccountBalanceCreditController get to =>
      Get.find<AccountBalanceCreditController>();

  AccountBalanceCreditController({required FinancialRepository repository})
    : _repository = repository;

  final FinancialRepository _repository;

  final Rxn<FinancialAccountModel> account = Rxn<FinancialAccountModel>();

  final TextEditingController amountController = TextEditingController();
  final TextEditingController performedByController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  final RxBool isSubmitting = false.obs;

  List<FinancialAccountModel> get accounts {
    return filterAllAccountsForCashShiftRouting(
      accounts: FinancialAccountsController.to.accounts,
      operation: CashShiftRoutingOperation.externalCredit,
      routing: activeCashShiftRoutingContextOrNull(),
    );
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;

    final selected = account.value;
    if (selected == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona una cuenta.'),
      );
      return;
    }

    final amountCop = extractNumbersOnly(amountController.text) ?? 0;
    if (amountCop <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica un monto mayor que cero.'),
      );
      return;
    }

    final performedBy = performedByController.text.trim();
    if (performedBy.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica el nombre de quien registra el ingreso.',
        ),
      );
      return;
    }
    if (performedBy.length > kBalanceTransferPerformedByNameMaxLength) {
      CustomSnackbar.showFailure(
        ValidationFailure(
          'El nombre no puede superar $kBalanceTransferPerformedByNameMaxLength caracteres.',
        ),
      );
      return;
    }

    final note = noteController.text.trim();
    if (note.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Escribe una nota que explique el motivo del ingreso.',
        ),
      );
      return;
    }
    if (note.length > kAccountBalanceCreditNoteMaxLength) {
      CustomSnackbar.showFailure(
        ValidationFailure(
          'La nota no puede superar $kAccountBalanceCreditNoteMaxLength caracteres.',
        ),
      );
      return;
    }

    isSubmitting.value = true;
    try {
      validateAccountForCashShiftRouting(
        account: selected,
        operation: CashShiftRoutingOperation.externalCredit,
        routing: activeCashShiftRoutingContextOrNull(),
      );
      LoggerService.info(
        'AccountBalanceCreditController',
        'Ingreso saldo cuenta=${selected.id} por $amountCop COP',
      );
      await _repository.creditAccountBalance(
        accountId: selected.id,
        amountCop: amountCop,
        performedByName: performedBy,
        note: note,
        shiftId: activeCashShiftIdOrNull(),
      );
      LoggerService.success(
        'AccountBalanceCreditController',
        'Ingreso registrado',
      );
      Get.back();
      CustomSnackbar.showSuccess(
        title: 'Listo',
        message: 'Saldo agregado a la cuenta',
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    performedByController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
