import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Listado de deudores y préstamos activos de cobra diarios.
class DailyLendingController extends GetxController {
  static DailyLendingController get to => Get.find<DailyLendingController>();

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
    searchController.addListener(_syncSearchQuery);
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

  void _syncSearchQuery() {
    searchQuery.value = searchController.text;
  }

  void updateSearch(String value) {
    if (searchController.text == value) {
      searchQuery.value = value;
      return;
    }
    searchController.text = value;
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  bool get isSearching => searchQuery.value.trim().isNotEmpty;

  List<LoanBorrowerModel> get visibleBorrowers {
    final q = searchQuery.value.trim().toLowerCase();
    var list = List<LoanBorrowerModel>.from(borrowers);
    if (q.isNotEmpty) {
      list = list.where((b) => _matchesBorrowerSearch(b, q)).toList();
    }
    list.sort((a, b) => a.fullName.compareTo(b.fullName));
    return list;
  }

  /// Total por cobrar de los deudores visibles según la búsqueda.
  int get visibleActiveRemainingCop => visibleBorrowers.fold<int>(
    0,
    (sum, b) => sum + activeRemainingForBorrower(b.id),
  );

  bool _matchesBorrowerSearch(LoanBorrowerModel borrower, String query) {
    if (borrower.fullName.toLowerCase().contains(query)) return true;
    if (borrower.address.toLowerCase().contains(query)) return true;
    if (borrower.phone.toLowerCase().contains(query)) return true;

    final queryDigits = query.replaceAll(RegExp(r'[^\d]'), '');
    if (queryDigits.isEmpty) return false;
    final phoneDigits = borrower.phone.replaceAll(RegExp(r'[^\d]'), '');
    return phoneDigits.contains(queryDigits);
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
