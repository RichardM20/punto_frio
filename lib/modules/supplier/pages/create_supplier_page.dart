import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/supplier/supplier.dart';

/// Abre alta de proveedor en bottom sheet.
Future<void> openCreateSupplierSheet() async {
  final saved = await Get.bottomSheet<bool>(
    const CreateSupplierPage(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  );

  if (saved == true) {
    CustomSnackbar.showSuccess(
      title: 'Proveedor creado',
      message: 'El proveedor fue registrado correctamente.',
    );
  }
}

/// Formulario de alta de proveedor en hoja modal.
class CreateSupplierPage extends GetView<CreateSupplierController> {
  const CreateSupplierPage({super.key});

  Future<void> _submit() async {
    final id = await controller.submit();
    if (id == null) return;
    if (Get.isBottomSheetOpen ?? false) {
      Get.back<bool>(result: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;
    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Nuevo proveedor',
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.30),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Registra la ficha del proveedor. Campos opcionales: teléfono y email.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: controller.nameController,
                label: 'Nombre del proveedor',
                icon: Icons.person_outline,
                validator: (_) => null,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: controller.phoneController,
                label: 'Teléfono (opcional)',
                icon: Icons.phone_outlined,
                maxLength: 10,
                validator: (_) => null,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: controller.emailController,
                label: 'Email (opcional)',
                icon: Icons.alternate_email,
                keyboardType: TextInputType.emailAddress,
                validator: (_) => null,
              ),
            ],
          ),
        ),
      ),
      footer: Obx(
        () => PrimaryButton(
          label: 'Guardar proveedor',
          icon: Icons.save_outlined,
          isLoading: controller.isSubmitting.value,
          onPressed:
              (!controller.canSubmitDraft.value ||
                  controller.isSubmitting.value)
              ? null
              : _submit,
        ),
      ),
    );
  }
}
