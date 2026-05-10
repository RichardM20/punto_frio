import 'package:get/get.dart';
import 'package:flutter/material.dart';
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
      selectedRange = Rx<DateTimeRange>(initialDayRange());

  final PurchaseRepository _repository;

  /// Rango activo **[inicio, fin)** para historial (compatible con [PeriodSelector]).
  final Rx<DateTimeRange> selectedRange;

  final RxList<PurchaseModel> purchases = <PurchaseModel>[].obs;
  final RxList<PurchaseDetailModel> details = <PurchaseDetailModel>[].obs;
  final RxList<PaymentSplit> paymentSplits = <PaymentSplit>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isDetailLoading = false.obs;

  /// Carga compras del día actual al iniciar el controlador.
  @override
  void onInit() {
    super.onInit();
    LoggerService.info(
      'PurchaseHistoryController',
      'Inicializando historial de compras',
    );
    loadPurchasesForRange();
  }

  /// Recarga compras del rango activo o del [range] recibido.
  ///
  /// Convención: [DateTimeRange.end] es exclusivo para consultas Firestore.
  Future<void> loadPurchasesForRange({DateTimeRange? range}) async {
    selectedRange.value = range ?? selectedRange.value;
    isLoading.value = true;
    try {
      purchases.value = await _repository.getPurchases(
        startInclusive: selectedRange.value.start,
        endExclusive: selectedRange.value.end,
      );
      LoggerService.success(
        'PurchaseHistoryController',
        'Compras cargadas: ${purchases.length} (rango ${selectedRange.value.start} - ${selectedRange.value.end})',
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

  /// Suma de [PurchaseModel.totalCost] del listado del rango cargado.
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
