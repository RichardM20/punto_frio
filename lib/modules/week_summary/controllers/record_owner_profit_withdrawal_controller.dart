import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Formulario de retiro de ganancia del dueño (Recaudar).
class RecordOwnerProfitWithdrawalController extends GetxController {
  static RecordOwnerProfitWithdrawalController get to =>
      Get.find<RecordOwnerProfitWithdrawalController>();

  RecordOwnerProfitWithdrawalController({
    required FinancialRepository repository,
    required this.calendarMonthKey,
    required this.suggestedAmountCop,
    required this.onSuccess,
  }) : _repository = repository;

  final FinancialRepository _repository;
  final String calendarMonthKey;
  final int suggestedAmountCop;
  final Future<void> Function() onSuccess;

  final Rxn<FinancialAccountModel> account = Rxn<FinancialAccountModel>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController performedByController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  final RxBool isSubmitting = false.obs;

  List<FinancialAccountModel> get accounts {
    return filterAllAccountsForCashShiftRouting(
      accounts: FinancialAccountsController.to.accounts,
      operation: CashShiftRoutingOperation.outboundPayment,
      routing: activeCashShiftRoutingContextOrNull(),
    );
  }

  @override
  void onInit() {
    super.onInit();
    amountController.text = suggestedAmountCop.toString();
    final name = UserSessionStorageService.instance.userName.trim();
    if (name.isNotEmpty) {
      performedByController.text = name;
    }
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
        const ValidationFailure('Indica el nombre de quien registra el retiro.'),
      );
      return;
    }

    isSubmitting.value = true;
    try {
      validateAccountForCashShiftRouting(
        account: selected,
        operation: CashShiftRoutingOperation.outboundPayment,
        routing: activeCashShiftRoutingContextOrNull(),
      );
      assertSufficientAccountBalanceForDebit(
        account: selected,
        amountCop: amountCop,
      );
      await _repository.recordOwnerProfitWithdrawal(
        calendarMonthKey: calendarMonthKey,
        accountId: selected.id,
        amountCop: amountCop,
        performedByName: performedBy,
        suggestedAmountCop: suggestedAmountCop,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
        shiftId: activeCashShiftIdOrNull(),
      );
      Get.back();
      CustomSnackbar.showSuccess(
        title: 'Listo',
        message: 'Retiro registrado para $calendarMonthKey',
      );
      await onSuccess();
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
