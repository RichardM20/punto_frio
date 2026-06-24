import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../controllers/account_balance_credit_controller.dart';

/// Pantalla para registrar ingreso de saldo a una cuenta (dinero que entra al negocio).
class AccountBalanceCreditPage extends GetView<AccountBalanceCreditController> {
  const AccountBalanceCreditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingresar saldo'),
        actions: [
          IconButton(
            tooltip: 'Historial de ingresos',
            onPressed: () => Get.toNamed(Routes.ACCOUNT_BALANCE_CREDIT_HISTORY),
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
              color: AppDesignColors.successSurface,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppDesignColors.onSuccess,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Registra dinero que ingresa al negocio (retiros, '
                        'aportes, correcciones). Aumenta el saldo de la cuenta '
                        'y el total «Total en cuentas».',
                        style: AppDesignTextStyles.regularInter13(
                          AppDesignColors.onSuccessStrong,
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
                  'No hay cuentas activas. Crea una en Inventario.',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onWarning,
                  ),
                );
              }
              return CustomDropdownHideUnderline<FinancialAccountModel>(
                label: 'Cuenta',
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
              labelText: 'Nota (obligatoria)',
              hintText: 'Ej: retiro en cajero para caja menor; aporte de socio',
              minLines: 2,
              maxLines: 4,
              maxLength: kAccountBalanceCreditNoteMaxLength,
            ),
            const SizedBox(height: 24),
            Obx(
              () => PrimaryButton(
                label: 'Confirmar ingreso',
                icon: Icons.savings_outlined,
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
