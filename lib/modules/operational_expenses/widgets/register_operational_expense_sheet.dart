import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/register_operational_expense_controller.dart';

/// Abre la hoja de alta de gasto operativo (misma lógica que el formulario anterior).
void openRegisterOperationalExpenseSheet() {
  Get.bottomSheet<void>(
    const RegisterOperationalExpenseSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Formulario de gasto operativo dentro de un bottom sheet.
class RegisterOperationalExpenseSheet
    extends GetView<RegisterOperationalExpenseController> {
  const RegisterOperationalExpenseSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.7;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Registrar gasto',
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AppDesignColors.primaryExtraLight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppDesignColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Los gastos operativos no compran mercancía: no '
                          'modifican inventario ni costos. El monto se descuenta '
                          'del saldo de la cuenta elegida.',
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: controller.descriptionController,
                labelText: 'Descripción',
                hintText: 'Ej. Recarga de hielo, envío moto',
                icon: Icons.notes_outlined,
                validator: (_) => null,
              ),
              const SizedBox(height: 16),
              Obx(() {
                final list = controller.accounts;
                if (list.isEmpty) {
                  return Text(
                    'No hay cuentas activas. Crea una en Inventario.',
                    style: AppDesignTextStyles.regularInter14(
                      AppDesignColors.onWarning,
                    ),
                  );
                }
                return CustomDropdownHideUnderline<FinancialAccountModel>(
                  label: 'Cuenta (de la que sale el pago)',
                  initialValue: controller.account.value,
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
                  onChanged: (a) => controller.account.value = a,
                );
              }),
              const SizedBox(height: 16),
              PriceInputField(
                controller: controller.amountController,
                labelText: 'Monto (COP)',
                hintText: 'Ej: 25000',
                prefixIcon: Icons.attach_money,
                validator: (_) => null,
              ),
              const SizedBox(height: 16),
              Obx(
                () => CustomDropdownHideUnderline<OperationalExpenseCategory>(
                  label: 'Categoría',
                  initialValue: controller.category.value,
                  items: OperationalExpenseCategory.values
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                      )
                      .toList(),
                  onChanged: (c) {
                    if (c != null) controller.category.value = c;
                  },
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                if (controller.category.value !=
                    OperationalExpenseCategory.other) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: controller.otherNoteController,
                      labelText: 'Detalle (opcional)',
                      hintText: 'Especifica el tipo de gasto',
                      icon: Icons.label_outline,
                      validator: (_) => null,
                    ),
                    const SizedBox(height: 8),
                  ],
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      footer: Obx(
        () => PrimaryButton(
          label: 'Guardar gasto',
          icon: Icons.save_outlined,
          isLoading: controller.isSubmitting.value,
          onPressed: controller.isSubmitting.value ? null : controller.submit,
        ),
      ),
    );
  }
}
