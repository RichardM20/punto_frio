import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debt_detail_controller.dart';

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

  /// Valida cuenta y monto, delega en [DebtDetailController.registerPayment] y cierra la hoja si OK.
  Future<void> _submit() async {
    final acc = _selectedAccount.value;
    if (acc == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona una cuenta.'),
      );
      return;
    }
    final amount = extractNumbersOnly(_amountC.text) ?? 0;
    if (amount <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica un monto válido.'),
      );
      return;
    }
    final debt = controller.debt.value;
    if (debt == null) return;
    if (amount > debt.remainingAmountCop) {
      CustomSnackbar.showFailure(
        const ValidationFailure('El monto supera el saldo pendiente.'),
      );
      return;
    }
    final split = PaymentSplit.fromAccount(account: acc, amountCop: amount);
    final ok = await controller.registerPayment(
      RegisterDebtPaymentParams(
        debtId: controller.debtId,
        userId: controller.userId,
        amountCop: amount,
        split: split,
      ),
    );
    if (ok) {
      Get.back<void>();
      CustomSnackbar.showSuccess(title: 'Listo', message: 'Abono registrado');
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;
    final theme = Theme.of(context);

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
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              );
            }),

            PaymentMethodAccountSelector(
              paymentMethod: _paymentMethod,
              selectedAccount: _selectedAccount,
              onSelectAccount: (a) => _selectedAccount.value = a,
              accountDropdownLabel: 'Cuenta de ingreso',
            ),

            PriceInputField(
              padding: EdgeInsets.zero,

              controller: _amountC,
              labelText: 'Monto (COP)',
              showCurrencyPrefix: false,
            ),
          ],
        ),
      ),
      footer: Obx(
        () => PrimaryButton(
          isLoading: controller.isSubmitting.value,
          label: 'Registrar',
          icon: Icons.save,
          onPressed: _submit,
        ),
      ),
    );
  }
}
