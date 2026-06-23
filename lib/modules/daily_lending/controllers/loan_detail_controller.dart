import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Detalle de un préstamo: plan, abonos y registro de pagos.
class LoanDetailController extends GetxController {
  static LoanDetailController get to => Get.find<LoanDetailController>();

  LoanDetailController({
    required this.loanId,
    required DailyLendingRepository repository,
  }) : _repository = repository;

  final String loanId;
  final DailyLendingRepository _repository;

  final loan = Rxn<DailyLoanModel>();
  final installments = <DailyLoanInstallmentModel>[].obs;
  final payments = <DailyLoanPaymentModel>[].obs;
  final loading = true.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    refreshDetails();
  }

  Future<void> refreshDetails({bool showLoadingOverlay = true}) async {
    if (showLoadingOverlay) loading.value = true;
    try {
      loan.value = await _repository.getLoan(loanId);
      installments.assignAll(await _repository.getInstallments(loanId));
      payments.assignAll(await _repository.getPayments(loanId));
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (showLoadingOverlay) loading.value = false;
    }
  }

  Future<bool> registerPayment(RegisterDailyLoanPaymentParams params) async {
    isSubmitting.value = true;
    try {
      await _repository.registerPayment(params);
      await refreshDetails(showLoadingOverlay: false);
      return true;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
