import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Historial de retiros y decisiones de reinversión del dueño.
class OwnerProfitDispositionHistoryController extends GetxController {
  static OwnerProfitDispositionHistoryController get to =>
      Get.find<OwnerProfitDispositionHistoryController>();

  OwnerProfitDispositionHistoryController({
    required FinancialRepository repository,
  }) : _repository = repository;

  final FinancialRepository _repository;

  final RxBool isLoading = true.obs;
  final RxList<OwnerProfitWithdrawalRecord> withdrawals =
      <OwnerProfitWithdrawalRecord>[].obs;
  final RxList<OwnerProfitReinvestDecisionRecord> reinvestDecisions =
      <OwnerProfitReinvestDecisionRecord>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repository.getOwnerProfitWithdrawals(),
        _repository.getOwnerProfitReinvestDecisions(),
      ]);
      withdrawals.assignAll(results[0] as List<OwnerProfitWithdrawalRecord>);
      reinvestDecisions.assignAll(
        results[1] as List<OwnerProfitReinvestDecisionRecord>,
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      isLoading.value = false;
    }
  }
}
