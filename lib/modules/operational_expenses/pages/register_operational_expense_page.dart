import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/register_operational_expense_controller.dart';

/// Formulario de alta de gasto operativo (egreso en cuenta).
class RegisterOperationalExpensePage
    extends GetView<RegisterOperationalExpenseController> {
  const RegisterOperationalExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar gasto'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
      ),
      body: ResponsiveScrollableForm(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.blueGrey.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.blueGrey.shade800),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Los gastos operativos no compran mercancía: no '
                        'modifican inventario ni costos. El monto se descuenta '
                        'del saldo de la cuenta elegida.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blueGrey.shade900,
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
              label: 'Descripción',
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
                  style: TextStyle(color: Colors.orange.shade800),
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
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.label),
                      ),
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
                    label: 'Detalle (opcional)',
                    hintText: 'Especifica el tipo de gasto',
                    icon: Icons.label_outline,
                    validator: (_) => null,
                  ),
                  const SizedBox(height: 8),
                ],
              );
            }),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Fecha del gasto'),
              subtitle: Obx(
                () => Text(controller.expenseDateLabel(locale)),
              ),
              onTap: () => controller.pickExpenseDate(context),
            ),
            const SizedBox(height: 24),
            Obx(
              () => PrimaryButton(
                label: 'Guardar gasto',
                icon: Icons.save_outlined,
                isLoading: controller.isSubmitting.value,
                onPressed: controller.isSubmitting.value
                    ? null
                    : controller.submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
