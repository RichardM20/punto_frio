import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador de historial para ventas diarias y detalle por transacción.
class HistoryController extends GetxController {
  static HistoryController get to => Get.find<HistoryController>();

  HistoryController({required SalesRepository repository})
    : _repository = repository,
      filterDay = Rx<DateTime>(_dateOnly(DateTime.now()));

  final SalesRepository _repository;

  /// Día calendario seleccionado para filtrar (UI: header / date picker).
  final Rx<DateTime> filterDay;

  final RxList<SaleModel> sales = <SaleModel>[].obs;
  final RxList<SaleDetailModel> details = <SaleDetailModel>[].obs;
  final RxList<PaymentSplit> paymentSplits = <PaymentSplit>[].obs;
  final RxBool isLoading = true.obs;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Carga ventas del día actual al iniciar el controlador.
  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'HistoryController',
      'Inicializando controlador de historial de ventas',
    );
    loadSalesForDay();
  }

  /// Carga ventas del día indicado; sin [day] usa [filterDay] actual.
  Future<void> loadSalesForDay({DateTime? day}) async {
    final normalized = day != null ? _dateOnly(day) : filterDay.value;
    filterDay.value = normalized;
    isLoading.value = true;
    try {
      sales.value = await _repository.getSales(onDate: normalized);
      LoggerService.success(
        'HistoryController',
        'Ventas cargadas: ${sales.length} (día ${filterDay.value})',
      );
    } catch (e) {
      LoggerService.error('HistoryController', 'Error cargando ventas', e);
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }

  /// Recarga el día seleccionado (pull-to-refresh).
  Future<void> refreshCurrentDay() => loadSalesForDay();

  /// Suma de [SaleModel.totalFinal] del listado del día cargado.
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
