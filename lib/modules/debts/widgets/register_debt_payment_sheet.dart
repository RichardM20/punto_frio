import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debt_detail_controller.dart';

/// Abre la hoja para registrar un abono (misma envoltura que otros bottom sheets del proyecto).
void openRegisterDebtPaymentSheet(
  BuildContext context,
  DebtDetailController controller,
) {
  final d = controller.debt.value;
  if (d == null || d.status != DebtStatus.open) return;

  Get.bottomSheet<void>(
    RegisterDebtPaymentSheet(controller: controller),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

/// Contenido del abono: superficie opaca, título fijo y pie con acción principal.
class RegisterDebtPaymentSheet extends StatefulWidget {
  const RegisterDebtPaymentSheet({super.key, required this.controller});

  final DebtDetailController controller;

  @override
  State<RegisterDebtPaymentSheet> createState() =>
      _RegisterDebtPaymentSheetState();
}

class _RegisterDebtPaymentSheetState extends State<RegisterDebtPaymentSheet> {
  late final TextEditingController _amountC;
  late final Rx<AccountType> _paymentMethod;
  late final Rxn<FinancialAccountModel> _selectedAccount;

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
    final debt = widget.controller.debt.value;
    if (debt == null) return;
    if (amount > debt.remainingAmountCop) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'El monto supera el saldo pendiente.',
        ),
      );
      return;
    }
    final split = PaymentSplit.fromAccount(
      account: acc,
      amountCop: amount,
    );
    final ok = await widget.controller.registerPayment(
      RegisterDebtPaymentParams(
        debtId: widget.controller.debtId,
        userId: widget.controller.userId,
        amountCop: amount,
        split: split,
      ),
    );
    if (mounted && ok) {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;
    final theme = Theme.of(context);
    final insetBottom = MediaQuery.viewInsetsOf(context).bottom;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Registrar abono',
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 14, 20, 12 + insetBottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              final debt = widget.controller.debt.value;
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
            PriceInputField(
              controller: _amountC,
              labelText: 'Monto (COP)',
              showCurrencyPrefix: false,
            ),
            const SizedBox(height: 12),
            PaymentMethodAccountSelector(
              paymentMethod: _paymentMethod,
              selectedAccount: _selectedAccount,
              onSelectAccount: (a) => _selectedAccount.value = a,
              accountDropdownLabel: 'Cuenta de ingreso',
            ),
          ],
        ),
      ),
      footer: PrimaryButton(
        label: 'Registrar',
        icon: Icons.save,
        onPressed: _submit,
      ),
    );
  }
}
