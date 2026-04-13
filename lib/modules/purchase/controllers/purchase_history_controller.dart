import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Controlador del historial de compras (surtidos) y detalle por transacción.
///
/// Delega lectura en [PurchaseRepository.getPurchases] y [PurchaseRepository.getPurchaseDetails].
class PurchaseHistoryController extends GetxController {
  static PurchaseHistoryController get to =>
      Get.find<PurchaseHistoryController>();

  PurchaseHistoryController({required PurchaseRepository repository})
    : _repository = repository,
      filterDay = Rx<DateTime>(_dateOnly(DateTime.now()));

  final PurchaseRepository _repository;

  /// Día calendario seleccionado para filtrar (UI: header / date picker).
  final Rx<DateTime> filterDay;

  final RxList<PurchaseModel> purchases = <PurchaseModel>[].obs;
  final RxList<PurchaseDetailModel> details = <PurchaseDetailModel>[].obs;
  final RxList<PaymentSplit> paymentSplits = <PaymentSplit>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isDetailLoading = false.obs;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Carga compras del día actual al iniciar el controlador.
  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'PurchaseHistoryController',
      'Inicializando historial de compras',
    );
    loadPurchasesForDay();
  }

  /// Recarga compras del día indicado (hora local; solo usan año/mes/día).
  ///
  /// Sin [day], usa y mantiene [filterDay] actual.
  Future<void> loadPurchasesForDay({DateTime? day}) async {
    final normalized = day != null ? _dateOnly(day) : filterDay.value;
    filterDay.value = normalized;
    isLoading.value = true;
    try {
      purchases.value = await _repository.getPurchases(onDate: normalized);
      LoggerService.success(
        'PurchaseHistoryController',
        'Compras cargadas: ${purchases.length} (día ${filterDay.value})',
      );
    } catch (e) {
      LoggerService.error(
        'PurchaseHistoryController',
        'Error cargando compras',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }

  /// Recarga el mismo día que la última consulta (pull-to-refresh).
  Future<void> refreshCurrentDay() => loadPurchasesForDay();

  /// Suma de [PurchaseModel.totalCost] del listado del día cargado.
  int get dailyTotal =>
      purchases.fold(0, (sum, purchase) => sum + purchase.totalCost);

  /// Carga líneas de detalle y tramos de pago para el bottom sheet.
  Future<void> loadDetails(PurchaseModel purchase) async {
    LoggerService.info(
      'PurchaseHistoryController',
      'Cargando detalle de compra: ${purchase.id}',
    );
    isDetailLoading.value = true;
    details.clear();
    paymentSplits.clear();
    try {
      final lines = _repository.getPurchaseDetails(purchase.id);
      final splits = _repository.getPurchasePaymentSplits(purchase.id);
      final results = await Future.wait([lines, splits]);
      details.value = results[0] as List<PurchaseDetailModel>;
      paymentSplits.value = results[1] as List<PaymentSplit>;
      LoggerService.success(
        'PurchaseHistoryController',
        'Detalle: ${details.length} líneas, ${paymentSplits.length} tramos',
      );
    } catch (e) {
      LoggerService.error(
        'PurchaseHistoryController',
        'Error cargando detalle: ${purchase.id}',
        e,
      );
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isDetailLoading.value = false;
    }
  }

  /// Vacía detalle y tramos al cerrar el bottom sheet de compra.
  void clearDetails() {
    details.clear();
    paymentSplits.clear();
  }
}
