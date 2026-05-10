import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador para detalle de proveedor: deuda total, movimientos del periodo
/// (pagos y altas de deuda) y registro vía repositorio.
class SupplierDetailController extends GetxController {
  static SupplierDetailController get to =>
      Get.find<SupplierDetailController>();

  /// Crea el controlador del detalle de proveedor.
  SupplierDetailController({
    required this.supplierId,
    required OperationalExpenseRepository repository,
  }) : _repository = repository;

  final String supplierId;
  final OperationalExpenseRepository _repository;

  final supplier = Rxn<SupplierModel>();

  DateTimeRange<DateTime>? rangeSeleted;

  /// Pagos y deudas del periodo seleccionado, ordenados por fecha descendente.
  final periodMovements = <SupplierBalanceMovementModel>[].obs;

  final loading = true.obs;
  final isSubmitting = false.obs;
  final isLoadingMovements = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshDetail(range: initialDayRange());
    refreshSupplier();
  }

  Future<void> refreshSupplier() async {
    loading.value = true;
    final supplier = await _repository.getSupplier(supplierId);
    this.supplier.value = supplier;
    loading.value = false;
  }

  /// Recarga proveedor y ambos historiales con el periodo seleccionado.
  Future<void> refreshDetail({DateTimeRange<DateTime>? range}) async {
    isLoadingMovements.value = true;
    try {
      rangeSeleted = range ?? rangeSeleted;
      final start = rangeSeleted!.start;
      final end = rangeSeleted!.end;

      final payments = await _repository.getSupplierMovements(
        supplierId: supplierId,
        movementType: SupplierMovementType.payment,
        startInclusive: start,
        endExclusive: end,
      );
      final debts = await _repository.getSupplierMovements(
        supplierId: supplierId,
        movementType: SupplierMovementType.newDebt,
        startInclusive: start,
        endExclusive: end,
      );
      final merged = [...payments, ...debts]
        ..sort((a, b) => b.movementDate.compareTo(a.movementDate));
      periodMovements.assignAll(merged);
      getPaymentPeriodTotalCop();
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      isLoadingMovements.value = false;
    }
  }

  /// Registra movimiento en proveedor y actualiza detalle.
  Future<bool> registerMovement(RegisterSupplierMovementParams params) async {
    isSubmitting.value = true;
    try {
      isLoadingMovements.value = true;

      await _repository.registerSupplierMovement(params);
      await refreshDetail();
      if (params.movementType == SupplierMovementType.newDebt) {
        addOutstandingDebtCop(params.amountCop);
      }
      isLoadingMovements.value = false;
      return true;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  final paymentPeriodTotalCop = Rx<int>(0);

  /// Total de pagos en el período activo (solo movimientos tipo pago).
  void getPaymentPeriodTotalCop() {
    paymentPeriodTotalCop.value = periodMovements
        .where((m) => m.movementType == SupplierMovementType.payment)
        .fold(0, (sum, item) => sum + item.amountCop);
  }

  /// Agrega la deuda al saldo reconocido por pagar del proveedor.
  /// Para no tener que hacer un refreshDetail completo.
  void addOutstandingDebtCop(int amountCop) {
    final supplier = this.supplier.value;
    if (supplier == null) return;
    final updatedSupplier = supplier.copyWith(
      outstandingDebtCop: supplier.outstandingDebtCop + amountCop,
    );
    this.supplier.value = updatedSupplier;
    refreshDetail();
  }
}
