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
    sales.bindStream(_repository.getSalesToday());
    ever(sales, (_) => isLoading.value = false);
  }

  int get dailyTotal => sales.fold(0, (sum, sale) => sum + sale.total);

  /// Carga el detalle de una venta seleccionada para mostrar en UI.
  Future<void> loadDetails(String saleId) async {
    try {
      details.value = await _repository.getSaleDetails(saleId);
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }
}
