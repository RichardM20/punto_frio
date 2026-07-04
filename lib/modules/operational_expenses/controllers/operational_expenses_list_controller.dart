import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Listado de gastos operativos con filtro Día / Semana / Mes.
class OperationalExpensesListController extends GetxController {
  static OperationalExpensesListController get to =>
      Get.find<OperationalExpensesListController>();

  /// Crea el controlador con repositorio de gastos y proveedores.
  OperationalExpensesListController({
    required OperationalExpenseRepository repository,
  }) : _repository = repository;

  final OperationalExpenseRepository _repository;

  final expenses = <OperationalExpenseModel>[].obs;
  final loading = false.obs;
  DateTimeRange<DateTime>? rangeSeleted;

  @override
  void onInit() {
    super.onInit();
    loadRange(range: initialDayRange());
  }

  Future<void> loadRange({DateTimeRange<DateTime>? range}) async {
    loading.value = true;
    try {
      rangeSeleted = range ?? rangeSeleted;

      final list = await _repository.getOperationalExpenses(
        startInclusive: rangeSeleted!.start,
        endExclusive: rangeSeleted!.end,
      );
      expenses.assignAll(list);
      getPeriodTotalCop();
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      loading.value = false;
    }
  }

  /// Suma de [amount_cop] en el periodo actual.
  final periodTotalCop = Rx<int>(0);
  void getPeriodTotalCop() {
    periodTotalCop.value = expenses.fold<int>(0, (sum, e) => sum + e.amountCop);
  }
}
