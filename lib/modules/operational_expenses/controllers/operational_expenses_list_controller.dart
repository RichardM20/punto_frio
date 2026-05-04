import 'dart:async';

import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Listado de gastos operativos con filtro Día / Semana / Mes.
class OperationalExpensesListController extends GetxController {
  /// Crea el controlador con repositorio de gastos y proveedores.
  OperationalExpensesListController({
    required OperationalExpenseRepository repository,
  }) : _repository = repository;

  final OperationalExpenseRepository _repository;

  final periodFilter = SupplierPeriodFilter.day.obs;
  final expenses = <OperationalExpenseModel>[].obs;

  StreamSubscription<List<OperationalExpenseModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    _subscribe();
    ever(periodFilter, (_) => _subscribe());
  }

  void _subscribe() {
    _sub?.cancel();
    final range = supplierRangeForFilter(periodFilter.value);
    _sub = _repository
        .watchOperationalExpenses(
          startInclusive: range.$1,
          endExclusive: range.$2,
        )
        .listen(expenses.assignAll);
  }

  /// Cambia el periodo del listado (el stream se re-enlaza vía [ever]).
  void changePeriod(SupplierPeriodFilter value) {
    if (periodFilter.value == value) return;
    periodFilter.value = value;
  }

  /// Suma de [amount_cop] en el periodo actual.
  int get periodTotalCop =>
      expenses.fold<int>(0, (sum, e) => sum + e.amountCop);

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
