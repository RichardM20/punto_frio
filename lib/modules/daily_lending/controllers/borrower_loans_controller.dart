import 'dart:async';

import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Préstamos de un deudor específico.
class BorrowerLoansController extends GetxController {
  static BorrowerLoansController get to =>
      Get.find<BorrowerLoansController>();

  BorrowerLoansController({
    required this.borrowerId,
    required DailyLendingRepository repository,
  }) : _repository = repository;

  final String borrowerId;
  final DailyLendingRepository _repository;

  final borrower = Rxn<LoanBorrowerModel>();
  final loans = <DailyLoanModel>[].obs;
  final loading = true.obs;

  StreamSubscription<List<DailyLoanModel>>? _loansSub;

  @override
  void onInit() {
    super.onInit();
    _loadBorrower();
    _loansSub = _repository
        .watchLoans(borrowerId: borrowerId)
        .listen((list) {
          loans.assignAll(list);
          loading.value = false;
        });
  }

  @override
  void onClose() {
    _loansSub?.cancel();
    super.onClose();
  }

  Future<void> refreshBorrower() => _loadBorrower();

  Future<void> _loadBorrower() async {
    try {
      borrower.value = await _repository.getBorrower(borrowerId);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    }
  }

  int get totalRemainingCop => loans
      .where((l) => l.status == DailyLoanStatus.active)
      .fold<int>(0, (sum, l) => sum + l.remainingAmountCop);

  int get activeLoanCount =>
      loans.where((l) => l.status == DailyLoanStatus.active).length;
}
