import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Formulario de creación de préstamo con preview en vivo.
class CreateLoanController extends GetxController {
  static CreateLoanController get to => Get.find<CreateLoanController>();

  CreateLoanController({
    required this.borrowerId,
    required DailyLendingRepository repository,
  }) : _repository = repository;

  final String borrowerId;
  final DailyLendingRepository _repository;

  final principalC = TextEditingController();
  final rateC = TextEditingController(
    text: DailyLoanCalculator.defaultInterestRatePercent.toStringAsFixed(0),
  );
  final termValueC = TextEditingController(text: '1');

  final termUnit = DailyLoanTermUnit.months.obs;
  final amountInputMode = DailyLoanAmountInputMode.principal.obs;
  final selectedAccount = Rxn<FinancialAccountModel>();
  final isSubmitting = false.obs;
  final preview = Rxn<DailyLoanSchedulePreview>();

  final _calculator = const DailyLoanCalculator();

  Worker? _accountsWorker;

  @override
  void onInit() {
    super.onInit();
    principalC.addListener(_rebuildPreview);
    rateC.addListener(_rebuildPreview);
    termValueC.addListener(_rebuildPreview);
    ever(termUnit, (_) => _rebuildPreview());
    ever(amountInputMode, (_) => _rebuildPreview());
    _ensureDefaultDisbursementAccount();
    if (Get.isRegistered<FinancialAccountsController>()) {
      _accountsWorker = ever<List<FinancialAccountModel>>(
        FinancialAccountsController.to.accounts,
        (_) => _ensureDefaultDisbursementAccount(),
      );
    }
    _rebuildPreview();
  }

  /// Preselecciona la primera cuenta activa cuando aún no hay elección manual.
  void _ensureDefaultDisbursementAccount() {
    if (selectedAccount.value != null) return;
    if (!Get.isRegistered<FinancialAccountsController>()) return;
    final accounts = FinancialAccountsController.to.accounts;
    if (accounts.isEmpty) return;
    selectedAccount.value = accounts.first;
  }

  @override
  void onClose() {
    _accountsWorker?.dispose();
    principalC.dispose();
    rateC.dispose();
    termValueC.dispose();
    super.onClose();
  }

  int get _termValue => int.tryParse(termValueC.text.trim()) ?? 0;

  /// Una cuota por cada unidad de plazo (día, semana, quincena o mes).
  int get _installmentCount => _termValue;

  double get _interestRatePercent {
    if (amountInputMode.value == DailyLoanAmountInputMode.totalDue) return 0;
    return double.tryParse(rateC.text.replaceAll(',', '.')) ??
        DailyLoanCalculator.defaultInterestRatePercent;
  }

  void _rebuildPreview() {
    final termValue = _termValue;
    final installmentCount = _installmentCount;
    final rate = _interestRatePercent;
    final amountRaw = extractNumbersOnly(principalC.text) ?? 0;

    if (termValue <= 0 || installmentCount <= 0) {
      preview.value = null;
      return;
    }

    final principal = amountInputMode.value == DailyLoanAmountInputMode.totalDue
        ? _resolvedPrincipalCop()
        : amountRaw;

    if (principal <= 0) {
      preview.value = null;
      return;
    }

    preview.value = _calculator.buildSchedule(
      principalCop: principal,
      interestRatePercent: rate,
      termUnit: termUnit.value,
      termValue: termValue,
      installmentCount: installmentCount,
      startDate: DateTime.now(),
    );
  }

  int _resolvedPrincipalCop() {
    final amountRaw = extractNumbersOnly(principalC.text) ?? 0;
    return amountRaw;
  }

  Future<String?> submit() async {
    final principal = _resolvedPrincipalCop();
    final rate = _interestRatePercent;
    final termValue = _termValue;
    final installmentCount = _installmentCount;
    final account = selectedAccount.value;
    if (principal <= 0) {
      CustomSnackbar.showFailure(
        ValidationFailure(
          amountInputMode.value == DailyLoanAmountInputMode.totalDue
              ? 'Indica un monto total válido y completa el plazo.'
              : 'Indica un monto válido a prestar.',
        ),
      );
      return null;
    }
    if (termValue <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica un plazo válido.'),
      );
      return null;
    }
    if (account == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona la cuenta de desembolso.'),
      );
      return null;
    }

    isSubmitting.value = true;
    try {
      final totalDueRaw = extractNumbersOnly(principalC.text) ?? 0;
      final loanId = await _repository.createLoan(
        CreateDailyLoanParams(
          borrowerId: borrowerId,
          principalCop: principal,
          interestRatePercent: rate,
          termUnit: termUnit.value,
          termValue: termValue,
          installmentCount: installmentCount,
          disbursementAccountId: account.id,
          amountInputMode: amountInputMode.value,
          totalDueCop: amountInputMode.value == DailyLoanAmountInputMode.totalDue
              ? totalDueRaw
              : null,
        ),
      );
      CustomSnackbar.showSuccess(
        title: 'Préstamo creado',
        message: 'El capital se desembolsó desde ${account.name}.',
      );
      return loanId;
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }
}
