import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador de historial para ventas diarias y detalle por transacción.
class HistoryController extends GetxController {
  static HistoryController get to => Get.find<HistoryController>();

  HistoryController({required SalesRepository repository})
    : _repository = repository,
      selectedRange = Rx<DateTimeRange>(initialDayRange());

  final SalesRepository _repository;

  /// Rango activo **[inicio, fin)** para historial (compatible con [PeriodSelector]).
  final Rx<DateTimeRange> selectedRange;

  final RxList<SaleModel> sales = <SaleModel>[].obs;
  final RxList<SaleDetailModel> details = <SaleDetailModel>[].obs;
  final RxList<PaymentSplit> paymentSplits = <PaymentSplit>[].obs;
  final RxBool isLoading = true.obs;

  /// Carga ventas del día actual al iniciar el controlador.
  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'HistoryController',
      'Inicializando controlador de historial de ventas',
    );
    loadSalesForRange();
  }

  /// Carga ventas del rango activo o del [range] recibido.
  ///
  /// Convención: [DateTimeRange.end] es exclusivo para consultas Firestore.
  Future<void> loadSalesForRange({DateTimeRange? range}) async {
    selectedRange.value = range ?? selectedRange.value;
    isLoading.value = true;
    try {
      sales.value = await _repository.getSales(
        startInclusive: selectedRange.value.start,
        endExclusive: selectedRange.value.end,
      );
      LoggerService.success(
        'HistoryController',
        'Ventas cargadas: ${sales.length} (rango ${selectedRange.value.start} - ${selectedRange.value.end})',
      );
    } catch (e) {
      LoggerService.error('HistoryController', 'Error cargando ventas', e);
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }

  /// Suma de [SaleModel.totalFinal] del listado del rango cargado.
  int get dailyTotal => sales.fold(0, (sum, sale) => sum + sale.totalFinal);

  /// Carga líneas de detalle y tramos de pago (subcolección o fallback desde [sale]).
  Future<void> loadDetails(SaleModel sale) async {
    LoggerService.info(
      'HistoryController',
      'Cargando detalles de venta: ${sale.id}',
    );
    details.clear();
    paymentSplits.clear();
    try {
      final lines = _repository.getSaleDetails(sale.id);
      final splits = _repository.getSalePaymentSplits(sale.id);
      final results = await Future.wait([lines, splits]);
      details.value = results[0] as List<SaleDetailModel>;
      paymentSplits.value = results[1] as List<PaymentSplit>;
      LoggerService.success(
        'HistoryController',
        'Detalles cargados: ${details.length} ítems, ${paymentSplits.length} tramos (${sale.id})',
      );
    } catch (e) {
      LoggerService.error(
        'HistoryController',
        'Error cargando detalles de venta: ${sale.id}',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  /// Limpia líneas y tramos del detalle al cerrar el bottom sheet.
  void clearDetails() {
    details.clear();
    paymentSplits.clear();
  }
}
