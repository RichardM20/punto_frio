import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Estado del historial de transferencias internas entre cuentas.
class BalanceTransferHistoryController extends GetxController {
  static BalanceTransferHistoryController get to =>
      Get.find<BalanceTransferHistoryController>();

  BalanceTransferHistoryController({required FinancialRepository repository})
    : _repository = repository;

  final FinancialRepository _repository;

  final RxList<BalanceTransferRecord> transfers = <BalanceTransferRecord>[].obs;
  final RxBool isLoading = true.obs;

  /// Carga historial al iniciar la pantalla.
  @override
  void onInit() {
    super.onInit();
    loadTransfers();
  }

  /// Recarga el historial ordenado por fecha descendente.
  Future<void> loadTransfers() async {
    isLoading.value = true;
    try {
      transfers.value = await _repository.getBalanceTransfers();
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }
}
