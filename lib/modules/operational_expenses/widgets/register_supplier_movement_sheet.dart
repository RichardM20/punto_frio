import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/operational_expenses.dart';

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

  Future _submit() async {
    final amount = extractNumbersOnly(_amountController.text) ?? 0;
    final ok = await widget.controller.registerMovement(
      RegisterSupplierMovementParams(
        supplierId: widget.controller.supplierId,
        amountCop: amount,
        note: _noteController.text.trim(),
        movementType: widget.movementType,
      ),
    );

    if (!ok) return;
    if (mounted) {
      Navigator.of(context).pop(true);

      CustomSnackbar.showSuccess(
        title: 'Movimiento registrado',
        message: 'El saldo del proveedor se actualizó correctamente.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.movementType == SupplierMovementType.payment
        ? 'Registrar abono'
        : 'Registrar nueva deuda';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          PriceInputField(
            controller: _amountController,
            labelText: 'Monto (COP)',
            showCurrencyPrefix: false,
          ),
          const SizedBox(height: 8),
          CustomMultilineTextField(
            controller: _noteController,
            label: 'Nota obligatoria',
            hintText: 'Describe este movimiento',
          ),
          const SizedBox(height: 12),
          Obx(
            () => PrimaryButton(
              label: 'Guardar',
              icon: Icons.save_outlined,
              isLoading: widget.controller.isSubmitting.value,
              onPressed: widget.controller.isSubmitting.value ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}
