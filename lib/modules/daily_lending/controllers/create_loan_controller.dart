import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Formulario de creación de préstamo con preview en vivo.
class CreateLoanController extends GetxController {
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
  final installmentCountC = TextEditingController(text: '1');

  final termUnit = DailyLoanTermUnit.months.obs;
  final interestMode = DailyLoanInterestMode.fixed.obs;
  final amountInputMode = DailyLoanAmountInputMode.principal.obs;
  final selectedAccount = Rxn<FinancialAccountModel>();
  final isSubmitting = false.obs;
  final preview = Rxn<DailyLoanSchedulePreview>();

  final _calculator = const DailyLoanCalculator();

  @override
  void onInit() {
    super.onInit();
    principalC.addListener(_rebuildPreview);
    rateC.addListener(_rebuildPreview);
    termValueC.addListener(_rebuildPreview);
    installmentCountC.addListener(_rebuildPreview);
    ever(termUnit, (_) => _rebuildPreview());
    ever(interestMode, (_) => _rebuildPreview());
    ever(amountInputMode, (_) => _rebuildPreview());
    _rebuildPreview();
  }

  @override
  void onClose() {
    principalC.dispose();
    rateC.dispose();
    termValueC.dispose();
    installmentCountC.dispose();
    super.onClose();
  }

  void _rebuildPreview() {
    final termValue = int.tryParse(termValueC.text.trim()) ?? 0;
    final installmentCount = int.tryParse(installmentCountC.text.trim()) ?? 0;
    final amountRaw = extractNumbersOnly(principalC.text) ?? 0;

    if (amountInputMode.value == DailyLoanAmountInputMode.totalDue) {
      if (amountRaw <= 0 || termValue <= 0 || installmentCount <= 0) {
        preview.value = null;
        return;
      }
      final principal = _resolvedPrincipalCop();
      preview.value = _calculator.buildScheduleFromTotalDueAmount(
        totalDueCop: amountRaw,
        principalCop: principal > 0 ? principal : amountRaw,
        termUnit: termUnit.value,
        termValue: termValue,
        installmentCount: installmentCount,
        startDate: DateTime.now(),
      );
      return;
    }

    final principal = amountRaw;
    final rate =
        double.tryParse(rateC.text.replaceAll(',', '.')) ??
        DailyLoanCalculator.defaultInterestRatePercent;
    if (principal <= 0 || termValue <= 0 || installmentCount <= 0) {
      preview.value = null;
      return;
    }
    preview.value = _calculator.buildSchedule(
      principalCop: principal,
      interestRatePercent: rate,
      interestMode: interestMode.value,
      termUnit: termUnit.value,
      termValue: termValue,
      installmentCount: installmentCount,
      startDate: DateTime.now(),
    );
  }

  int _resolvedPrincipalCop() {
    final amountRaw = extractNumbersOnly(principalC.text) ?? 0;
    if (amountInputMode.value == DailyLoanAmountInputMode.principal) {
      return amountRaw;
    }
    if (amountRaw <= 0) return 0;
    final rate =
        double.tryParse(rateC.text.replaceAll(',', '.')) ??
        DailyLoanCalculator.defaultInterestRatePercent;
    final termValue = int.tryParse(termValueC.text.trim()) ?? 0;
    if (termValue <= 0) return 0;
    return _calculator.derivePrincipalFromTotalDue(
      totalDueCop: amountRaw,
      interestRatePercent: rate,
      interestMode: interestMode.value,
      termUnit: termUnit.value,
      termValue: termValue,
    );
  }

  Future<String?> submit() async {
    final principal = _resolvedPrincipalCop();
    final rate =
        double.tryParse(rateC.text.replaceAll(',', '.')) ??
        DailyLoanCalculator.defaultInterestRatePercent;
    final termValue = int.tryParse(termValueC.text.trim()) ?? 0;
    final installmentCount = int.tryParse(installmentCountC.text.trim()) ?? 0;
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
    if (termValue <= 0 || installmentCount <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica plazo y número de cuotas válidos.'),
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
          interestMode: interestMode.value,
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
