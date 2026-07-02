import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Hoja para liquidar todos los fiados abiertos visibles del deudor.
class RegisterDebtorFullPaymentSheet extends StatefulWidget {
  const RegisterDebtorFullPaymentSheet({
    super.key,
    required this.openDebts,
    required this.totalAmountCop,
  });

  final List<DebtModel> openDebts;
  final int totalAmountCop;

  @override
  State<RegisterDebtorFullPaymentSheet> createState() =>
      _RegisterDebtorFullPaymentSheetState();
}

class _RegisterDebtorFullPaymentSheetState
    extends State<RegisterDebtorFullPaymentSheet> {
  late final Rx<AccountType> _paymentMethod;
  late final Rxn<FinancialAccountModel> _selectedAccount;

  @override
  void initState() {
    super.initState();
    _paymentMethod = AccountType.cash.obs;
    _selectedAccount = Rxn<FinancialAccountModel>();
  }

  Future<void> _confirmPayment() async {
    final acc = _selectedAccount.value;
    if (acc == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona una cuenta.'),
      );
      return;
    }

    final debtsController = Get.find<DebtsController>();
    if (debtsController.isSubmittingDebtorFullPayment.value) return;

    Get.back<void>();

    showBlockingLoadingDialog(
      title: 'Liquidando cuentas por cobrar…',
      subtitle: 'Registrando el pago en la cuenta seleccionada.',
    );
    try {
      final settled = await debtsController.registerDebtorFullPayment(
        openDebts: widget.openDebts,
        account: acc,
        shiftId: activeCashShiftIdOrNull(),
      );
      if (settled > 0) {
        CustomSnackbar.showSuccess(
          title: 'Listo',
          message:
              'Se liquidaron $settled cuentas por cobrar por ${widget.totalAmountCop.toCOP}.',
        );
      }
    } finally {
      dismissBlockingLoadingDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.65;
    final count = widget.openDebts.length;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Pagar todo',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(
              'Total a cobrar: ${widget.totalAmountCop.toCOP}',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.primary,
              ),
            ),
            Text(
              count == 1
                  ? 'Se liquidará 1 cuenta por cobrar abierta.'
                  : 'Se liquidarán $count cuentas por cobrar abiertas.',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
            PaymentMethodAccountSelector(
              paymentMethod: _paymentMethod,
              selectedAccount: _selectedAccount,
              onSelectAccount: (a) => _selectedAccount.value = a,
              accountDropdownLabel: 'Cuenta de ingreso',
              routingOperation: CashShiftRoutingOperation.inboundCollection,
            ),
          ],
        ),
      ),
      footer: Obx(() {
        final loading =
            Get.find<DebtsController>().isSubmittingDebtorFullPayment.value;
        return PrimaryButton(
          isLoading: loading,
          label: 'Confirmar pago',
          icon: Icons.payments_outlined,
          color: AppDesignColors.primary,
          onPressed: loading ? null : _confirmPayment,
        );
      }),
    );
  }
}
