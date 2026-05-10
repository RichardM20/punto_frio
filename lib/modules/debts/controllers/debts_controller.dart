import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Filtro de listado de deudas en [DebtsPage].
enum DebtListFilter { all, open, paid }

/// Listado global de fiados (stream). La pantalla principal solo lista **con saldo**;
/// el filtro Con saldo / Pagados / Todos está en la pantalla por deudor.
class DebtsController extends GetxController {
  /// Crea el controlador con el repositorio de deudas.
  DebtsController({required DebtRepository repository})
    : _repository = repository;

  final DebtRepository _repository;

  /// Lista reactiva tal como llega del stream (sin filtrar).
  final debtList = <DebtModel>[].obs;

  /// Texto del campo de búsqueda (sincronizado con [searchController]).
  final searchQuery = ''.obs;

  /// Campo «Buscar por deudor»; al cambiar el texto actualiza [searchQuery].
  final searchController = TextEditingController();

  StreamSubscription<List<DebtModel>>? _debtsSub;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    _debtsSub = _repository.watchDebts().listen(debtList.assignAll);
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
