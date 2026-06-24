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
  final borrower = Rxn<LoanBorrowerModel>();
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
      final fetchedLoan = await _repository.getLoan(loanId);
      loan.value = fetchedLoan;

      if (fetchedLoan == null) {
        borrower.value = null;
        installments.clear();
        payments.clear();
        return;
      }

      final results = await Future.wait<Object?>([
        _repository.getBorrower(fetchedLoan.borrowerId),
        _repository.getInstallments(loanId),
        _repository.getPayments(loanId),
      ]);

      borrower.value = results[0] as LoanBorrowerModel?;
      installments.assignAll(results[1]! as List<DailyLoanInstallmentModel>);
      payments.assignAll(results[2]! as List<DailyLoanPaymentModel>);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (showLoadingOverlay) loading.value = false;
    }
  }

  Future<bool> registerPayment(
    RegisterDailyLoanPaymentParams params, {
    bool settleFullBalance = false,
  }) async {
    final validation = validateInstallmentScopedPayment(
      amountCop: params.amountCop,
      remainingAmountCop: loan.value?.remainingAmountCop ?? 0,
      currentDue: currentInstallmentDue,
      settleFullBalance: settleFullBalance,
    );
    if (validation != null) {
      CustomSnackbar.showFailure(ValidationFailure(validation));
      return false;
    }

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

  /// Cuota pendiente a cobrar según abonos y fecha actual.
  DailyLoanInstallmentDueInfo? get currentInstallmentDue {
    final currentLoan = loan.value;
    if (currentLoan == null) return null;
    return resolveCurrentInstallmentDue(
      installments: installments.toList(),
      paidAmountCop: currentLoan.paidAmountCop,
      remainingAmountCop: currentLoan.remainingAmountCop,
    );
  }

  List<DailyLoanInstallmentRowView> get installmentRows {
    final currentLoan = loan.value;
    if (currentLoan == null) return const [];
    return buildInstallmentRowViews(
      installments: installments.toList(),
      paidAmountCop: currentLoan.paidAmountCop,
    );
  }
}
