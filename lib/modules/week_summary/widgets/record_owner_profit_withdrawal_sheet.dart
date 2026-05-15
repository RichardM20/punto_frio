import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/controllers/record_owner_profit_withdrawal_controller.dart';

/// Abre hoja para registrar retiro de ganancia del dueño (Recaudar).
void openRecordOwnerProfitWithdrawalSheet({
  required String calendarMonthKey,
  required int suggestedAmountCop,
  required Future<void> Function() onSuccess,
}) {
  if (Get.isRegistered<RecordOwnerProfitWithdrawalController>()) {
    Get.delete<RecordOwnerProfitWithdrawalController>();
  }
  Get.put(
    RecordOwnerProfitWithdrawalController(
      repository: Get.find<FinancialRepository>(),
      calendarMonthKey: calendarMonthKey,
      suggestedAmountCop: suggestedAmountCop,
      onSuccess: onSuccess,
    ),
  );
  Get.bottomSheet<void>(
    const RecordOwnerProfitWithdrawalSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
  ).whenComplete(() {
    if (Get.isRegistered<RecordOwnerProfitWithdrawalController>()) {
      Get.delete<RecordOwnerProfitWithdrawalController>();
    }
  });
}

/// Formulario Recaudar dentro de bottom sheet.
class RecordOwnerProfitWithdrawalSheet
    extends GetView<RecordOwnerProfitWithdrawalController> {
  const RecordOwnerProfitWithdrawalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.75;
    final theme = Theme.of(context);

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Recaudar ganancia del dueño',
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                'Mes: ${controller.calendarMonthKey} · Sugerido: '
                '${controller.suggestedAmountCop.toCOP}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Obx(() {
                final list = controller.accounts;
                if (list.isEmpty) {
                  return Text(
                    'No hay cuentas activas. Crea una en Inventario.',
                    style: TextStyle(color: theme.colorScheme.error),
                  );
                }
                return CustomDropdownHideUnderline<FinancialAccountModel>(
                  label: 'Cuenta (de la que sale el retiro)',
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
              PriceInputField(
                controller: controller.amountController,
                labelText: 'Monto a recaudar (COP)',
                hintText: 'Ej: ${controller.suggestedAmountCop}',
                prefixIcon: Icons.attach_money,
                validator: (_) => null,
              ),
              CustomTextField(
                controller: controller.performedByController,
                label: 'Registrado por',
                icon: Icons.person_outline,
                validator: (_) => null,
              ),
              CustomTextField(
                controller: controller.noteController,
                label: 'Nota (opcional)',
                hintText: 'Ej. Retiro mensual a caja personal',
                icon: Icons.notes_outlined,
                validator: (_) => null,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      footer: Obx(
        () => PrimaryButton(
          label: 'Confirmar retiro',
          icon: Icons.account_balance,
          isLoading: controller.isSubmitting.value,
          onPressed: controller.isSubmitting.value ? null : controller.submit,
        ),
      ),
    );
  }
}
