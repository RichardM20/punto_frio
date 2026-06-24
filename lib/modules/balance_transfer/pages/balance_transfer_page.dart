import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../controllers/balance_transfer_controller.dart';

/// Pantalla para mover saldo entre cuentas operativas (reubicación; no es ingreso ni gasto).
class BalanceTransferPage extends GetView<BalanceTransferController> {
  const BalanceTransferPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transferir saldo'),
        actions: [
          IconButton(
            tooltip: 'Historial de transferencias',
            onPressed: () => Get.toNamed(Routes.BALANCE_TRANSFER_HISTORY),
            icon: const Icon(Icons.history),
          ),
        ],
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
              color: AppDesignColors.primaryExtraLight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppDesignColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Solo reubicas dinero entre tus cuentas. El total '
                        '«Total en cuentas» del inventario no cambia.',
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
            Obx(() {
              final list = controller.accounts;
              if (list.isEmpty) {
                return Text(
                  'No hay cuentas activas. Crea al menos dos en Inventario.',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onWarning,
                  ),
                );
              }
              return CustomDropdownHideUnderline<FinancialAccountModel>(
                label: 'Cuenta origen',
                initialValue: controller.fromAccount.value,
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
                onChanged: controller.setFromAccount,
              );
            }),
            const SizedBox(height: 8),
            Obx(() {
              final from = controller.fromAccount.value;
              if (from == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Saldo disponible: ${from.currentBalance.toCOP}',
                  style: AppDesignTextStyles.semiboldInter13(
                    AppDesignColors.onSurfaceStrong,
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Obx(() {
              final candidates = controller.toAccountCandidates;
              if (candidates.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Agrega otra cuenta para poder transferir.',
                    style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onWarning,
                  ),
                  ),
                );
              }
              return CustomDropdownHideUnderline<FinancialAccountModel>(
                label: 'Cuenta destino',
                initialValue: controller.toAccount.value,
                items: candidates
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
                onChanged: (a) => controller.toAccount.value = a,
              );
            }),
            const SizedBox(height: 16),
            PriceInputField(
              controller: controller.amountController,
              labelText: 'Monto (COP)',
              hintText: 'Ej: 50000',
              prefixIcon: Icons.attach_money,
              validator: (_) => null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: controller.performedByController,
              labelText: 'Registrado por',
              hintText: 'Nombre de quien declara el movimiento',
              icon: Icons.person_outline,
              maxLength: kBalanceTransferPerformedByNameMaxLength,
            ),
            const SizedBox(height: 8),
            CustomMultilineTextField(
              controller: controller.noteController,
              labelText: 'Nota (opcional)',
              hintText: 'Ej: retiro para caja menor',
              minLines: 2,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Obx(
              () => PrimaryButton(
                label: 'Confirmar transferencia',
                icon: Icons.swap_horiz,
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
