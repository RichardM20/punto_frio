import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador del listado de proveedores y su saldo total adeudado.
class SuppliersController extends GetxController {
  /// Crea el controlador con su repositorio.
  SuppliersController({required OperationalExpenseRepository repository})
    : _repository = repository;

  final OperationalExpenseRepository _repository;
  final suppliers = <SupplierModel>[].obs;
  final searchController = TextEditingController();
  final searchQuery = ''.obs;

  StreamSubscription<List<SupplierModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(
      () => searchQuery.value = searchController.text,
    );
    _sub = _repository.watchSuppliers().listen(suppliers.assignAll);
  }

  @override
  void onClose() {
    _sub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// Proveedores visibles por nombre según búsqueda actual.
  List<SupplierModel> get visibleSuppliers {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return suppliers;
    return suppliers
        .where((item) => item.name.toLowerCase().contains(query))
        .toList();
  }

  /// Sumatoria global del saldo pendiente en todos los proveedores cargados.
  int get totalOutstandingCop {
    return suppliers.fold(
      0,
      (sum, supplier) => sum + supplier.outstandingBalanceCop,
    );
  }
}
