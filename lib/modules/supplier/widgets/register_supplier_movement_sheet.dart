import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/financial.dart';
import 'package:punto_frio_donde_angel/modules/supplier/supplier.dart';

/// Abre la hoja para registrar pago o deuda de proveedor.
void openRegisterSupplierMovementSheet({
  required SupplierMovementType movementType,
}) {
  Get.bottomSheet<void>(
    RegisterSupplierMovementSheet(movementType: movementType),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

/// Hoja modal para registrar pago o deuda reconocida con el proveedor.
class RegisterSupplierMovementSheet extends StatefulWidget {
  const RegisterSupplierMovementSheet({super.key, required this.movementType});

  final SupplierMovementType movementType;

  @override
  State<RegisterSupplierMovementSheet> createState() =>
      _RegisterSupplierMovementSheetState();
}

class _RegisterSupplierMovementSheetState
    extends State<RegisterSupplierMovementSheet> {
  final controller = SupplierDetailController.to;

  bool get _isDebt => widget.movementType == SupplierMovementType.newDebt;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  FinancialAccountModel? _account;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static const String _defaultPayTotalNote = 'Pago total del saldo pendiente.';

  /// Paga el saldo [SupplierModel.outstandingDebtCop] (si hay cuenta y nota por defecto si hace falta).
  Future<void> _payOutstandingTotal() async {
    final supplier = controller.supplier.value;
    if (supplier == null) return;
    final due = supplier.outstandingDebtCop;
    if (due <= 0) return;
    setState(() {
      _amountController.text = due.toString();
      if (_noteController.text.trim().isEmpty) {
        _noteController.text = _defaultPayTotalNote;
      }
    });
    await _submit();
  }

  Future<void> _submit() async {
    final amount = extractNumbersOnly(_amountController.text) ?? 0;
    if (amount <= 0) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Indica un monto mayor que cero.'),
      );
      return;
    }
    final note = _noteController.text.trim();
    if (note.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure('La nota es obligatoria.'),
      );
      return;
    }
    if (controller.supplier.value == null) return;
    var financialAccountId = '';
    if (!_isDebt) {
      final selected = _account;
      if (selected == null) {
        CustomSnackbar.showFailure(
          const ValidationFailure(
            'Selecciona la cuenta de la que sale el pago.',
          ),
        );
        return;
      }
      try {
        validateAccountForCashShiftRouting(
          account: selected,
          operation: CashShiftRoutingOperation.outboundPayment,
          routing: activeCashShiftRoutingContextOrNull(),
        );
        if (selected.currentBalance < amount) {
          CustomSnackbar.showError(
            title: 'Saldo insuficiente',
            message: insufficientAccountBalanceMessage(
              account: selected,
              amountCop: amount,
            ),
          );
          return;
        }
      } on ValidationFailure catch (e) {
        CustomSnackbar.showFailure(e);
        return;
      }
      financialAccountId = selected.id;
    }

    final ok = await controller.registerMovement(
      RegisterSupplierMovementParams(
        supplierId: controller.supplierId,
        amountCop: amount,
        note: note,
        movementType: widget.movementType,
        financialAccountId: financialAccountId,
        shiftId: activeCashShiftIdOrNull(),
      ),
    );

    if (!ok || !mounted) return;
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final title = _isDebt ? 'Agregar deuda' : 'Registrar pago';
    final maxH = MediaQuery.sizeOf(context).height * 0.62;
    final intro = _isDebt
        ? 'Registra cuánto le debes al proveedor y una nota que explique la deuda. No se descuenta ninguna cuenta hasta que registres un pago.'
        : 'Registra el pago: monto, cuenta de egreso y nota. Si hay deuda pendiente, el pago la reduce hasta saldarla.';

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: title,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                intro,
                style: AppDesignTextStyles.semiboldInter14(),
              ),
              if (!_isDebt)
                Obx(() {
                  final s = controller.supplier.value;
                  final due = s?.outstandingDebtCop ?? 0;
                  if (s != null && due > 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Por pagar: ${due.toCOP}',
                        style: AppDesignTextStyles.boldInter14(
                          AppDesignColors.primary,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              if (!_isDebt)
                Obx(() {
                  final list = filterAllAccountsForCashShiftRouting(
                    accounts: FinancialAccountsController.to.accounts,
                    operation: CashShiftRoutingOperation.outboundPayment,
                    routing: activeCashShiftRoutingContextOrNull(),
                  );
                  if (list.isEmpty) {
                    return Text(
                      activeCashShiftRoutingContextOrNull() != null
                          ? 'No hay cuenta de pago permitida en este turno '
                              '(efectivo: caja mayor; banco: cuentas bancarias activas).'
                          : 'No hay cuentas activas. Crea una en Inventario.',
                      style: AppDesignTextStyles.regularInter14(
                        AppDesignColors.onWarning,
                      ),
                    );
                  }
                  return CustomDropdownHideUnderline<FinancialAccountModel>(
                    label: 'Cuenta (de la que sale el pago)',
                    initialValue: _account,
                    items: list
                        .map(
                          (a) => DropdownMenuItem(
                            value: a,
                            child: Text(
                              '${a.name} · ${a.currentBalance.toCOP}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (a) => setState(() => _account = a),
                  );
                }),
              PriceInputField(
                controller: _amountController,
                onChanged: (value) => setState(() {}),
                labelText: 'Monto (COP)',
                showCurrencyPrefix: false,
              ),
              CustomMultilineTextField(
                controller: _noteController,
                onChanged: (value) => setState(() {}),
                labelText: 'Nota (obligatoria)',
                hintText: _isDebt
                    ? 'Ej.: Compra a crédito, mercancía pendiente de factura…'
                    : 'Ej.: Pago factura, abono acordado…',
              ),
            ],
          ),
        ),
      ),
      footer: Obx(() {
        final loading = controller.isSubmitting.value;
        final due = controller.supplier.value?.outstandingDebtCop ?? 0;
        final canPayTotal = !_isDebt && due > 0 && !loading;
        final canSubmit =
            !loading &&
            _noteController.text.isNotEmpty &&
            _amountController.text.isNotEmpty &&
            (_isDebt || _account != null);
        if (_isDebt) {
          return PrimaryButton(
            label: 'Guardar',
            icon: Icons.save_outlined,
            isLoading: loading,
            onPressed: canSubmit ? _submit : null,
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: OutlinedPrimaryButton(
                isLoading: loading,
                label: 'Pagar total',
                icon: Icons.payments_outlined,
                color: AppDesignColors.primary,
                onPressed: canPayTotal ? _payOutstandingTotal : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: 'Guardar',
                icon: Icons.save_outlined,
                isLoading: loading,
                onPressed: canSubmit ? _submit : null,
              ),
            ),
          ],
        );
      }),
    );
  }
}
