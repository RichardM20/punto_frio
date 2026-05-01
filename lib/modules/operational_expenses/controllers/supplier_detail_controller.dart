import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador para detalle de proveedor, movimientos y filtros de periodo.
class SupplierDetailController extends GetxController {
  /// Crea el controlador del detalle de proveedor.
  SupplierDetailController({
    required this.supplierId,
    required OperationalExpenseRepository repository,
  }) : _repository = repository;

  final String supplierId;
  final OperationalExpenseRepository _repository;

  final supplier = Rxn<SupplierModel>();
  final debtMovements = <SupplierBalanceMovementModel>[].obs;
  final paymentMovements = <SupplierBalanceMovementModel>[].obs;
  final periodFilter = SupplierPeriodFilter.day.obs;
  final loading = true.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshDetail();
  }

  /// Recarga proveedor y ambos historiales con el periodo seleccionado.
  Future<void> refreshDetail({bool showLoading = true}) async {
    if (showLoading) loading.value = true;
    try {
      final currentSupplier = await _repository.getSupplier(supplierId);
      supplier.value = currentSupplier;
      if (currentSupplier == null) {
        debtMovements.clear();
        paymentMovements.clear();
        return;
      }
      final range = supplierRangeForFilter(periodFilter.value);
      final debtsFuture = _repository.getSupplierMovements(
        supplierId: supplierId,
        movementType: SupplierMovementType.newDebt,
        startInclusive: range.$1,
        endExclusive: range.$2,
      );
      final paymentsFuture = _repository.getSupplierMovements(
        supplierId: supplierId,
        movementType: SupplierMovementType.payment,
        startInclusive: range.$1,
        endExclusive: range.$2,
      );
      debtMovements.assignAll(await debtsFuture);
      paymentMovements.assignAll(await paymentsFuture);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (showLoading) loading.value = false;
    }
  }

  /// Cambia filtro de periodo y recarga historial.
  Future<void> changePeriod(SupplierPeriodFilter value) async {
    if (periodFilter.value == value) return;
    periodFilter.value = value;
    await refreshDetail(showLoading: false);
  }

  /// Registra movimiento en proveedor y actualiza detalle.
  Future<bool> registerMovement(RegisterSupplierMovementParams params) async {
    isSubmitting.value = true;
    try {
      await _repository.registerSupplierMovement(params);
      await refreshDetail(showLoading: false);
      return true;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Total de nuevas deudas en el período activo.
  int get debtPeriodTotalCop {
    return debtMovements.fold(0, (sum, item) => sum + item.amountCop);
  }

  /// Total de abonos en el período activo.
  int get paymentPeriodTotalCop {
    return paymentMovements.fold(0, (sum, item) => sum + item.amountCop);
  }
}
