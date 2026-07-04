import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';

/// Alta de gasto operativo (egreso en cuenta; no compra de inventario).
///
/// Persistencia vía [OperationalExpenseRepository.registerOperationalExpense] →
/// [OperationalExpenseFirestoreService.registerOperationalExpense].
class RegisterOperationalExpenseController extends GetxController {
  static RegisterOperationalExpenseController get to =>
      Get.find<RegisterOperationalExpenseController>();

  /// Crea el formulario con repositorio inyectado.
  RegisterOperationalExpenseController({
    required OperationalExpenseRepository repository,
  }) : _repository = repository;

  final OperationalExpenseRepository _repository;

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController otherNoteController = TextEditingController();

  final Rxn<FinancialAccountModel> account = Rxn<FinancialAccountModel>();
  final Rx<OperationalExpenseCategory> category =
      OperationalExpenseCategory.utilities.obs;
  final Rx<DateTime> expenseDate = DateTime.now().obs;

  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final n = DateTime.now();
    expenseDate.value = DateTime(n.year, n.month, n.day);
  }

  /// Cuentas permitidas para egresos según turno de caja.
  List<FinancialAccountModel> get accounts {
    return filterAllAccountsForCashShiftRouting(
      accounts: FinancialAccountsController.to.accounts,
      operation: CashShiftRoutingOperation.outboundPayment,
      routing: activeCashShiftRoutingContextOrNull(),
    );
  }

  DateTime get _expenseDateOnly {
    final d = expenseDate.value;
    return DateTime(d.year, d.month, d.day);
  }

  /// Selector de fecha contable (BR-G05).
  Future<void> pickExpenseDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expenseDateOnly,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: Localizations.localeOf(context),
    );
    if (picked != null) {
      expenseDate.value = picked;
    }
  }

  /// Valida y registra el gasto; descuenta saldo en la misma transacción Firestore.
  Future<void> submit() async {
    if (isSubmitting.value) return;

    final desc = descriptionController.text.trim();
    if (desc.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Escribe una descripción del gasto.'),
      );
      return;
    }
    if (desc.length > 280) {
      CustomSnackbar.showFailure(
        const ValidationFailure('La descripción es demasiado larga.'),
      );
      return;
    }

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
      await _repository.registerOperationalExpense(
        RegisterOperationalExpenseParams(
          description: desc,
          amountCop: amountCop,
          category: category.value,
          financialAccountId: selected.id,
          expenseDate: _expenseDateOnly,
          otherCategoryNote: otherNoteController.text.trim(),
          shiftId: activeCashShiftIdOrNull(),
        ),
      );
      Get.back();
      CustomSnackbar.showSuccess(title: 'Listo', message: 'Gasto registrado');
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    descriptionController.dispose();
    amountController.dispose();
    otherNoteController.dispose();
    super.onClose();
  }
}
