import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/operational_expenses.dart';

/// Abre la hoja para registrar abono o nueva deuda de proveedor.
void openRegisterSupplierMovementSheet({
  required SupplierDetailController controller,
  required SupplierMovementType movementType,
}) {
  Get.bottomSheet<void>(
    RegisterSupplierMovementSheet(
      controller: controller,
      movementType: movementType,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );
}

/// Hoja modal para registrar abono o deuda nueva de proveedor.
class RegisterSupplierMovementSheet extends StatefulWidget {
  const RegisterSupplierMovementSheet({
    super.key,
    required this.controller,
    required this.movementType,
  });

  final SupplierDetailController controller;
  final SupplierMovementType movementType;

  @override
  State<RegisterSupplierMovementSheet> createState() =>
      _RegisterSupplierMovementSheetState();
}

class _RegisterSupplierMovementSheetState
    extends State<RegisterSupplierMovementSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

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
    final supplier = widget.controller.supplier.value;
    if (supplier == null) return;
    if (widget.movementType == SupplierMovementType.payment &&
        amount > supplier.outstandingBalanceCop) {
      CustomSnackbar.showFailure(
        ValidationFailure(
          'El abono (${amount.toCOP}) supera el saldo pendiente '
          '(${supplier.outstandingBalanceCop.toCOP}).',
        ),
      );
      return;
    }

    final ok = await widget.controller.registerMovement(
      RegisterSupplierMovementParams(
        supplierId: widget.controller.supplierId,
        amountCop: amount,
        note: note,
        movementType: widget.movementType,
      ),
    );

    if (!ok || !mounted) return;
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.movementType == SupplierMovementType.payment
        ? 'Registrar abono'
        : 'Registrar nueva deuda';
    final maxH = MediaQuery.sizeOf(context).height * 0.62;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: title,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(() {
                final s = widget.controller.supplier.value;
                if (s == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    widget.movementType == SupplierMovementType.payment
                        ? 'Saldo pendiente: ${s.outstandingBalanceCop.toCOP}'
                        : 'Tras guardar, el saldo aumentará en el monto indicado.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }),
              PriceInputField(
                controller: _amountController,
                labelText: 'Monto (COP)',
                showCurrencyPrefix: false,
              ),
              const SizedBox(height: 12),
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
          onPressed: widget.controller.isSubmitting.value ? null : _submit,
        ),
      ),
    );
  }
}
