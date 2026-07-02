import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class InventoryPage extends GetView<InventoryController> {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      AuthorizationService.instance.sessionRevision.value;
      final caps = AuthorizationService.instance.capabilities;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Inventario de Cervezas'),
          leading: IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'Ayuda',
            onPressed: () => Get.toNamed(Routes.HELP),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.logout_outlined,
                color: AppDesignColors.error,
              ),
              onPressed: () async {
                await AuthController.to.logout();
                Get.offAllNamed(Routes.LOGIN);
              },
            ),
          ],
        ),
        body: Column(
          spacing: 4,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FinancialAccountsSection(),
            const CashShiftReminderBanner(),

            if (caps.canCreateProducts)
              TextButton.icon(
                onPressed: openConfigureProductPage,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('AÑADIR PRODUCTO'),
                style: TextButton.styleFrom(
                  foregroundColor: AppDesignColors.primary,
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 12, right: 12),
                child: SingleChildScrollView(
                  child: InventoryQuickActionsSection(
                    actions: [
                      InventoryQuickActionItem(
                        label: 'Deudores',
                        icon: Icons.receipt_long,
                        onTap: () => Get.toNamed(Routes.DEBTS),
                      ),
                      if (caps.canManageCashShift)
                        InventoryQuickActionItem(
                          label: 'Cierre de caja',
                          icon: Icons.point_of_sale_outlined,
                          onTap: () => Get.toNamed(Routes.CASH_SHIFT),
                        ),
                      if (caps.canViewWeekSummary)
                        InventoryQuickActionItem(
                          label: 'Semana a semana',
                          icon: Icons.insights_outlined,
                          onTap: () => Get.toNamed(Routes.WEEK_SUMMARY),
                        ),
                      if (caps.canAccessSuppliers)
                        InventoryQuickActionItem(
                          label: 'Proveedores',
                          icon: Icons.storefront_outlined,
                          onTap: () => Get.toNamed(Routes.SUPPLIERS),
                        ),
                      if (caps.canAccessOperationalExpenses)
                        InventoryQuickActionItem(
                          label: 'Gastos',
                          icon: Icons.payments_outlined,
                          onTap: () => Get.toNamed(Routes.OPERATIONAL_EXPENSES),
                        ),

                      if (caps.canCreateAssistants) ...[
                        InventoryQuickActionItem(
                          label: 'Crear ayudante',
                          icon: Icons.person_add_alt_1,
                          onTap: openCreateAssistantPage,
                        ),
                        InventoryQuickActionItem(
                          label: 'Gestionar ayudantes',
                          icon: Icons.groups_outlined,
                          onTap: openAssistantsManagementPage,
                        ),
                      ],
                      if (caps.canAccessDailyLending)
                        InventoryQuickActionItem(
                          label: 'Cobra diarios',
                          icon: Icons.savings_outlined,
                          onTap: () => Get.toNamed(Routes.DAILY_LENDING),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
