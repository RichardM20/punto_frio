import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Abre la hoja para registrar un abono (misma envoltura que otros bottom sheets del proyecto).
void openRegisterDebtPaymentSheet() {
  Get.bottomSheet<void>(
    RegisterDebtPaymentSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

/// Contenido del abono: superficie opaca, título fijo y pie con acción principal.
class RegisterDebtPaymentSheet extends StatefulWidget {
  const RegisterDebtPaymentSheet({super.key});

  @override
  State<RegisterDebtPaymentSheet> createState() =>
      _RegisterDebtPaymentSheetState();
}

class _RegisterDebtPaymentSheetState extends State<RegisterDebtPaymentSheet> {
  late final TextEditingController _amountC;
  late final Rx<AccountType> _paymentMethod;
  late final Rxn<FinancialAccountModel> _selectedAccount;
  final DebtDetailController controller = DebtDetailController.to;

  @override
  void initState() {
    super.initState();
    _amountC = TextEditingController();
    _paymentMethod = AccountType.cash.obs;
    _selectedAccount = Rxn<FinancialAccountModel>();
  }

  @override
  void dispose() {
    _amountC.dispose();
    super.dispose();
  }

  /// Abono manual desde el campo de monto.
  Future<void> _submit() async {
    final amount = extractNumbersOnly(_amountC.text) ?? 0;
    await _registerPaymentAmount(amount);
  }

  /// Liquida el saldo pendiente con la cuenta ya elegida.
  Future<void> _payTotalDebt() async {
    final debt = controller.debt.value;
    if (debt == null || debt.remainingAmountCop <= 0) return;
    await _registerPaymentAmount(debt.remainingAmountCop);
  }

  /// Valida cuenta y monto; delega en [DebtDetailController.registerPayment] y cierra la hoja si OK.
  Future<void> _registerPaymentAmount(int amountCop) async {
    final acc = _selectedAccount.value;
    if (acc == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona una cuenta.'),
      );
      return;
    }
    if (amountCop <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica un monto válido.'),
      );
      return;
    }
    final debt = controller.debt.value;
    if (debt == null) return;
    if (amountCop > debt.remainingAmountCop) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El monto supera el saldo pendiente.'),
      );
      return;
    }
    try {
      final split = PaymentSplit.fromAccount(account: acc, amountCop: amountCop);
      validatePaymentSplitsForActiveShiftRouting(
        splits: [split],
        operation: CashShiftRoutingOperation.inboundCollection,
        catalog: FinancialAccountsController.to.accounts,
      );
      final ok = await controller.registerPayment(
        RegisterDebtPaymentParams(
          debtId: controller.debtId,
          amountCop: amountCop,
          split: split,
          shiftId: activeCashShiftIdOrNull(),
        ),
      );
      if (ok) {
        Get.back<void>();
        CustomSnackbar.showSuccess(title: 'Listo', message: 'Abono registrado');
      }
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Registrar abono',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Obx(() {
              final debt = controller.debt.value;
              if (debt == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Pendiente: ${debt.remainingAmountCop.toCOP}',
                  style: AppDesignTextStyles.semiboldInter14(
                    AppDesignColors.primary,
                  ),
                ),
              );
            }),

            PaymentMethodAccountSelector(
              paymentMethod: _paymentMethod,
              selectedAccount: _selectedAccount,
              onSelectAccount: (a) => _selectedAccount.value = a,
              accountDropdownLabel: 'Cuenta de ingreso',
              routingOperation: CashShiftRoutingOperation.inboundCollection,
            ),

            PriceInputField(
              controller: _amountC,
              labelText: 'Monto (COP)',
              showCurrencyPrefix: false,
            ),
          ],
        ),
      ),
      footer: Obx(() {
        final loading = controller.isSubmitting.value;
        final debt = controller.debt.value;
        final pending = debt?.remainingAmountCop ?? 0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: OutlinedPrimaryButton(
                isLoading: loading,
                label: 'Pagar total',
                icon: Icons.payments_outlined,
                color: AppDesignColors.primary,
                onPressed: pending > 0 ? _payTotalDebt : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                isLoading: loading,
                label: 'Registrar',
                icon: Icons.save,
                color: AppDesignColors.primary,
                onPressed: _submit,
              ),
            ),
          ],
        );
      }),
    );
  }
}
