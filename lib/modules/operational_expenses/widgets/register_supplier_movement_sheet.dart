import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/operational_expenses.dart';

/// Abre la hoja para registrar abono o nueva deuda de proveedor.
void openRegisterSupplierMovementSheet({
  required SupplierDetailController controller,
}) {
  Get.bottomSheet<void>(
    RegisterSupplierMovementSheet(controller: controller),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

/// Hoja modal para registrar abono o deuda nueva de proveedor.
class RegisterSupplierMovementSheet extends StatefulWidget {
  const RegisterSupplierMovementSheet({super.key, required this.controller});

  final SupplierDetailController controller;

  @override
  State<RegisterSupplierMovementSheet> createState() =>
      _RegisterSupplierMovementSheetState();
}

class _RegisterSupplierMovementSheetState
    extends State<RegisterSupplierMovementSheet> {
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
    if (widget.controller.supplier.value == null) return;
    final selected = _account;
    if (selected == null) {
      CustomSnackbar.showFailure(
        const ValidationFailure('Selecciona la cuenta de la que sale el pago.'),
      );
      return;
    }

    final ok = await widget.controller.registerMovement(
      RegisterSupplierMovementParams(
        supplierId: widget.controller.supplierId,
        amountCop: amount,
        note: note,
        movementType: SupplierMovementType.payment,
        financialAccountId: selected.id,
      ),
    );

    if (!ok || !mounted) return;
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    const title = 'Registrar pago';
    final maxH = MediaQuery.sizeOf(context).height * 0.62;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: title,
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Indica monto, cuenta de egreso y una nota que describa el pago.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              Obx(() {
                final list = FinancialAccountsController.to.accounts;
                if (list.isEmpty) {
                  return Text(
                    'No hay cuentas activas. Crea una en Inventario.',
                    style: TextStyle(color: Colors.orange.shade800),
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
                labelText: 'Monto (COP)',
                showCurrencyPrefix: false,
              ),
              CustomMultilineTextField(
                controller: _noteController,
                label: 'Nota obligatoria',
                hintText: 'Describe este movimiento',
              ),
            ],
          ),
        ),
      ),
      footer: Obx(
        () => PrimaryButton(
          label: 'Guardar',
          icon: Icons.save_outlined,
          isLoading: widget.controller.isSubmitting.value,
          onPressed: (widget.controller.isSubmitting.value || _account == null)
              ? null
              : _submit,
        ),
      ),
    );
  }
}
