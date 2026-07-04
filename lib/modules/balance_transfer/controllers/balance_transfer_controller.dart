import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../../financial/controllers/financial_accounts_controller.dart';

/// Formulario de transferencia de saldo entre cuentas activas (sin venta/compra).
///
/// Persistencia vía [FinancialRepository.transferBalance] → transacción atómica
/// en [FinancialFirestoreService.transferBalance] (saldos + documento `balance_transfers`).
class BalanceTransferController extends GetxController {
  static BalanceTransferController get to =>
      Get.find<BalanceTransferController>();

  BalanceTransferController({required FinancialRepository repository})
    : _repository = repository;

  final FinancialRepository _repository;

  /// Cuenta de la que se debita el monto.
  final Rxn<FinancialAccountModel> fromAccount = Rxn<FinancialAccountModel>();

  /// Cuenta que recibe el monto.
  final Rxn<FinancialAccountModel> toAccount = Rxn<FinancialAccountModel>();

  final TextEditingController amountController = TextEditingController();
  final TextEditingController performedByController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  /// `true` mientras corre [submit].
  final RxBool isSubmitting = false.obs;

  /// Lista reactiva de cuentas (mismo stream que el panel de inventario).
  List<FinancialAccountModel> get accounts =>
      FinancialAccountsController.to.accounts;

  /// Candidatos para destino: todas las activas excepto el origen elegido.
  List<FinancialAccountModel> get toAccountCandidates {
    final from = fromAccount.value;
    if (from == null) return List<FinancialAccountModel>.from(accounts);
    return accounts.where((a) => a.id != from.id).toList();
  }

  /// Asigna origen; si el destino coincidía con el nuevo origen, lo limpia.
  void setFromAccount(FinancialAccountModel? account) {
    fromAccount.value = account;
    if (toAccount.value != null && toAccount.value!.id == account?.id) {
      toAccount.value = null;
    }
  }

  /// Valida entradas, llama al repositorio y notifica éxito o error en snackbar.
  Future<void> submit() async {
    if (isSubmitting.value) return;

    final from = fromAccount.value;
    final to = toAccount.value;
    if (from == null || to == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona cuenta origen y destino.'),
      );
      return;
    }
    if (from.id == to.id) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'La cuenta destino debe ser distinta al origen.',
        ),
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
    if (amountCop > from.currentBalance) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'El monto supera el saldo disponible en el origen.',
        ),
      );
      return;
    }

    final performedBy = performedByController.text.trim();
    if (performedBy.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Indica el nombre de quien registra la transferencia.',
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

    final noteTrimmed = noteController.text.trim();
    final note = noteTrimmed.isEmpty ? null : noteTrimmed;

    isSubmitting.value = true;
    try {
      LoggerService.info(
        'BalanceTransferController',
        'Transferencia ${from.id} → ${to.id} por $amountCop COP',
      );
      await _repository.transferBalance(
        fromAccountId: from.id,
        toAccountId: to.id,
        amountCop: amountCop,
        performedByName: performedBy,
        note: note,
        shiftId: activeCashShiftIdOrNull(),
      );
      LoggerService.success(
        'BalanceTransferController',
        'Transferencia registrada',
      );
      Get.back();
      CustomSnackbar.showSuccess(
        title: 'Listo',
        message: 'Saldo transferido entre cuentas',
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
