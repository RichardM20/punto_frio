import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Listado de deudores y préstamos activos de cobra diarios.
class DailyLendingController extends GetxController {
  DailyLendingController({required DailyLendingRepository repository})
    : _repository = repository;

  final DailyLendingRepository _repository;

  final borrowers = <LoanBorrowerModel>[].obs;
  final loans = <DailyLoanModel>[].obs;
  final searchQuery = ''.obs;
  final searchController = TextEditingController();

  StreamSubscription<List<LoanBorrowerModel>>? _borrowersSub;
  StreamSubscription<List<DailyLoanModel>>? _loansSub;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    _borrowersSub = _repository.watchBorrowers().listen(borrowers.assignAll);
    _loansSub = _repository.watchLoans().listen(loans.assignAll);
  }

  @override
  void onClose() {
    _borrowersSub?.cancel();
    _loansSub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  List<LoanBorrowerModel> get visibleBorrowers {
    final q = searchQuery.value.trim().toLowerCase();
    var list = List<LoanBorrowerModel>.from(borrowers);
    if (q.isNotEmpty) {
      list = list
          .where(
            (b) =>
                b.fullName.toLowerCase().contains(q) ||
                b.phone.contains(q),
          )
          .toList();
    }
    list.sort((a, b) => a.fullName.compareTo(b.fullName));
    return list;
  }

  int activeRemainingForBorrower(String borrowerId) {
    return loans
        .where(
          (l) =>
              l.borrowerId == borrowerId &&
              l.status == DailyLoanStatus.active,
        )
        .fold<int>(0, (sum, l) => sum + l.remainingAmountCop);
  }

  int get totalActiveRemainingCop => loans
      .where((l) => l.status == DailyLoanStatus.active)
      .fold<int>(0, (sum, l) => sum + l.remainingAmountCop);
}
