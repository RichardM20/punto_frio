import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Historial de ingresos de saldo registrados en `account_balance_credits`.
class AccountBalanceCreditHistoryController extends GetxController {
  static AccountBalanceCreditHistoryController get to =>
      Get.find<AccountBalanceCreditHistoryController>();

  AccountBalanceCreditHistoryController({required FinancialRepository repository})
    : _repository = repository;

  final FinancialRepository _repository;

  final RxList<AccountBalanceCreditRecord> credits =
      <AccountBalanceCreditRecord>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadCredits();
  }

  Future<void> loadCredits() async {
    isLoading.value = true;
    try {
      credits.value = await _repository.getAccountBalanceCredits();
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }
}
