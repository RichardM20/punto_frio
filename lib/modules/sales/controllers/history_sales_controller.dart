import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador de historial para ventas diarias y detalle por transacción.
class HistoryController extends GetxController {
  final SalesRepository _repository;
  final RxList<SaleModel> sales = <SaleModel>[].obs;
  final RxList<SaleDetailModel> details = <SaleDetailModel>[].obs;
  final RxBool isLoading = true.obs;

  HistoryController({required SalesRepository repository})
    : _repository = repository;

  /// Vincula el stream de ventas del día al estado reactivo de la vista.
  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'HistoryController',
      'Inicializando controlador de historial de ventas',
    );
    sales.bindStream(_repository.getSalesToday());
    ever(sales, (_) {
      isLoading.value = false;
      LoggerService.success(
        'HistoryController',
        'Ventas del día cargadas: ${sales.length} ventas',
      );
    });
  }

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
