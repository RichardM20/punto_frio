import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Filtro de listado de deudas en [DebtsPage].
enum DebtListFilter { all, open, paid }

/// Listado global de fiados (stream). La pantalla principal solo lista **con saldo**;
/// el filtro Con saldo / Pagados / Todos está en la pantalla por deudor.
class DebtsController extends GetxController {
  static DebtsController get to => Get.find<DebtsController>();

  /// Crea el controlador con el repositorio de deudas.
  DebtsController({required DebtRepository repository})
    : _repository = repository;

  final DebtRepository _repository;

  /// Lista reactiva tal como llega del stream (sin filtrar).
  final debtList = <DebtModel>[].obs;

  /// Texto del campo de búsqueda (sincronizado con [searchController]).
  final searchQuery = ''.obs;

  /// Campo «Buscar por deudor» enlazado con [SearchProductInput].
  final searchController = TextEditingController();

  /// `true` mientras se liquida el saldo total del deudor (varios fiados).
  final isSubmittingDebtorFullPayment = false.obs;

  StreamSubscription<List<DebtModel>>? _debtsSub;

  @override
  void onInit() {
    super.onInit();
    _debtsSub = _repository.watchDebts().listen(debtList.assignAll);
  }

  /// Actualiza el filtro de búsqueda desde [SearchProductInput.onChanged].
  void updateSearchQuery(String value) {
    searchQuery.value = value;
  }

  @override
  void onClose() {
    _debtsSub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// Fiados **abiertos** que cumplen la búsqueda por nombre de deudor (pantalla principal).
  List<DebtModel> get visibleDebts {
    var list = debtList.where((d) => d.status == DebtStatus.open).toList();
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((d) => d.debtorName.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  /// Filas agrupadas por deudor para la lista principal (un deudor = una tarjeta).
  List<DebtorDebtGroup> get visibleDebtorGroups =>
      DebtorDebtGroup.fromDebts(visibleDebts);

  /// Suma del saldo pendiente de los fiados abiertos que cumplen la búsqueda en la pantalla principal.
  int get visibleOpenRemainingTotalCop =>
      visibleDebts.fold<int>(0, (sum, d) => sum + d.remainingAmountCop);

  /// Liquida el saldo pendiente de cada fiado abierto en [openDebts] con [account].
  ///
  /// Devuelve cuántos fiados se cerraron; `0` si no hubo cobros o falló la validación.
  Future<int> registerDebtorFullPayment({
    required List<DebtModel> openDebts,
    required FinancialAccountModel account,
    String? shiftId,
  }) async {
    final payable = openDebts
        .where((d) => d.status == DebtStatus.open && d.remainingAmountCop > 0)
        .toList();
    if (payable.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('No hay cuentas por cobrar con saldo.'),
      );
      return 0;
    }

    final totalCop = payable.fold<int>(
      0,
      (sum, d) => sum + d.remainingAmountCop,
    );

    isSubmittingDebtorFullPayment.value = true;
    try {
      final split = PaymentSplit.fromAccount(
        account: account,
        amountCop: totalCop,
      );
      validatePaymentSplitsForActiveShiftRouting(
        splits: [split],
        operation: CashShiftRoutingOperation.inboundCollection,
        catalog: FinancialAccountsController.to.accounts,
      );
      return await _repository.registerDebtorFullPayment(
        openDebts: payable,
        account: account,
        shiftId: shiftId,
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return 0;
    } finally {
      isSubmittingDebtorFullPayment.value = false;
    }
  }
}

/// Aplica [filter] a una lista de [DebtModel] (p. ej. fiados de un solo deudor).
List<DebtModel> debtsFilteredByStatus(
  List<DebtModel> debts,
  DebtListFilter filter,
) {
  switch (filter) {
    case DebtListFilter.open:
      return debts.where((d) => d.status == DebtStatus.open).toList();
    case DebtListFilter.paid:
      return debts.where((d) => d.status == DebtStatus.paid).toList();
    case DebtListFilter.all:
      return List<DebtModel>.from(debts);
  }
}
