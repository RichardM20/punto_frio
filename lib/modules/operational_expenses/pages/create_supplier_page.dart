import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/create_supplier_controller.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/widgets/create_supplier_confirmation_dialog_content.dart';

/// Formulario para registrar un proveedor (flujo y estética alineados a nuevo fiado).
class CreateSupplierPage extends GetView<CreateSupplierController> {
  const CreateSupplierPage({super.key});

  static const _canvasBackground = Color(0xFFF8F9FC);

  Future<void> _openConfirmDialog(BuildContext context) async {
    if (!controller.validateForSubmit()) return;
    await Get.dialog<void>(
      Obx(
        () => CustomAlertDialog(
          title: 'Confirmar proveedor',
          saveButtonLabel: 'CONFIRMAR',
          isLoading: controller.isSubmitting.value,
          content: CreateSupplierConfirmationDialogContent(
            name: controller.nameController.text.trim(),
            phone: controller.phoneController.text.trim(),
            initialBalanceCop:
                extractNumbersOnly(controller.initialBalanceController.text) ??
                0,
            initialNote: controller.initialNoteController.text.trim(),
          ),
          onSave: controller.isSubmitting.value
              ? null
              : () async {
                  final id = await controller.submit();
                  if (id == null) return;
                  if (Get.isDialogOpen ?? false) {
                    Get.back<void>();
                  }
                  CustomSnackbar.showSuccess(
                    title: 'Proveedor creado',
                    message: 'El proveedor fue registrado correctamente.',
                  );
                  Get.back<void>();
                },
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: _canvasBackground,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        scrolledUnderElevation: 2,
        iconTheme: IconThemeData(color: cs.primary),
        title: Text(
          'Nuevo proveedor',
          style: theme.textTheme.titleMedium?.copyWith(
            color: cs.primary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: ResponsiveScrollableForm(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: cs.primaryContainer.withValues(alpha: 0.35),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: cs.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Registra la ficha del proveedor. Si hay saldo inicial a '
                        'deber, la nota es obligatoria (se guarda un movimiento '
                        '«nueva deuda»).',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.nameController,
              label: 'Nombre del proveedor',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: controller.phoneController,
              label: 'Teléfono (opcional)',
              icon: Icons.phone_outlined,
              validator: (_) => null,
            ),
            const SizedBox(height: 10),
            PriceInputField(
              controller: controller.initialBalanceController,
              labelText: 'Saldo inicial a deber (COP)',
              showCurrencyPrefix: false,
              onChanged: (_) => controller.update(),
              validator: (_) => null,
            ),
            const SizedBox(height: 10),
            GetBuilder<CreateSupplierController>(
              builder: (_) {
                final hasInitialBalance = (controller
                    .initialBalanceController
                    .text
                    .trim()
                    .isNotEmpty);
                if (!hasInitialBalance) return const SizedBox.shrink();
                return CustomMultilineTextField(
                  controller: controller.initialNoteController,
                  label: 'Nota del saldo inicial (obligatoria)',
                  hintText: 'Ej: Saldo de mercancía entregada sin pago',
                );
              },
            ),
            const SizedBox(height: 24),
            GetBuilder<CreateSupplierController>(
              builder: (_) => Obx(
                () => PrimaryButton(
                  label: 'Revisar y confirmar',
                  icon: Icons.fact_check_outlined,
                  isLoading: controller.isSubmitting.value,
                  onPressed:
                      (!controller.canSubmitDraft ||
                          controller.isSubmitting.value)
                      ? null
                      : () => _openConfirmDialog(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
