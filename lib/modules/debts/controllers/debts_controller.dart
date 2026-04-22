import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/repositories/debt_repository.dart';

/// Filtro de listado de deudas en [DebtsPage].
enum DebtListFilter { all, open, paid }

/// Listado de deudas y filtro por estado.
class DebtsController extends GetxController {
  /// Crea el controlador con el repositorio de deudas.
  DebtsController({required DebtRepository repository})
    : _repository = repository;

  final DebtRepository _repository;

  /// Lista reactiva tal como llega del stream (sin filtrar).
  final debtList = <DebtModel>[].obs;

  /// Texto del campo de búsqueda (sincronizado con [searchController]).
  final searchQuery = ''.obs;

  /// Filtro por estado de deuda en pantalla.
  final filter = DebtListFilter.all.obs;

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

  /// Deudas visibles según búsqueda (deudor) y filtro de estado.
  List<DebtModel> get visibleDebts {
    var list = debtList.toList();
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where((d) => d.debtorName.toLowerCase().contains(q))
          .toList();
    }
    switch (filter.value) {
      case DebtListFilter.open:
        return list.where((d) => d.status == DebtStatus.open).toList();
      case DebtListFilter.paid:
        return list.where((d) => d.status == DebtStatus.paid).toList();
      case DebtListFilter.all:
        return list;
    }
  }
}
