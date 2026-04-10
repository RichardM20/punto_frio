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
  final RxBool isLoading = true.obs;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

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
    final normalized = day != null
        ? _dateOnly(day)
        : filterDay.value;
    filterDay.value = normalized;
    isLoading.value = true;
    try {
      sales.value = await _repository.getSales(onDate: normalized);
      LoggerService.success(
        'HistoryController',
        'Ventas cargadas: ${sales.length} (día ${filterDay.value})',
      );
    } catch (e) {
      LoggerService.error(
        'HistoryController',
        'Error cargando ventas',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }

  /// Recarga el día seleccionado (pull-to-refresh).
  Future<void> refreshCurrentDay() => loadSalesForDay();

  int get dailyTotal => sales.fold(0, (sum, sale) => sum + sale.totalFinal);

  /// Carga el detalle de una venta seleccionada para mostrar en UI.
  Future<void> loadDetails(String saleId) async {
    LoggerService.info(
      'HistoryController',
      'Cargando detalles de venta: $saleId',
    );
    try {
      details.value = await _repository.getSaleDetails(saleId);
      LoggerService.success(
        'HistoryController',
        'Detalles cargados: ${details.length} items para venta $saleId',
      );
    } catch (e) {
      LoggerService.error(
        'HistoryController',
        'Error cargando detalles de venta: $saleId',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }
}
