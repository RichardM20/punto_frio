import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/create_supplier_controller.dart';

/// Formulario para registrar un proveedor.
class CreateSupplierPage extends GetView<CreateSupplierController> {
  const CreateSupplierPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo proveedor')),
      body: ResponsiveScrollableForm(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            const SizedBox(height: 20),
            Obx(
              () => PrimaryButton(
                label: 'Guardar proveedor',
                icon: Icons.save_outlined,
                isLoading: controller.isSubmitting.value,
                onPressed: controller.isSubmitting.value
                    ? null
                    : () async {
                        final id = await controller.submit();
                        if (id == null) return;
                        CustomSnackbar.showSuccess(
                          title: 'Proveedor creado',
                          message: 'El proveedor fue registrado correctamente.',
                        );
                        Get.back();
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
