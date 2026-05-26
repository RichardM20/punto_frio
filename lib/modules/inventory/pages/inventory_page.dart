import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class InventoryPage extends GetView<InventoryController> {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Cervezas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.red),
            onPressed: () async {
              await AuthController.to.logout();
              Get.offAllNamed(Routes.LOGIN);
            },
          ),
        ],
      ),
      body: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FinancialAccountsSection(),
          TextButton.icon(
            onPressed: openConfigureProductPage,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('AÑADIR PRODUCTO'),
            style: TextButton.styleFrom(foregroundColor: AppDesignColors.primary),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                child: InventoryQuickActionsSection(
                  actions: [
                    InventoryQuickActionItem(
                      label: 'Deudores',
                      icon: Icons.receipt_long,
                      onTap: () => Get.toNamed(Routes.DEBTS),
                    ),
                    InventoryQuickActionItem(
                      label: 'Proveedores',
                      icon: Icons.storefront_outlined,
                      onTap: () => Get.toNamed(Routes.SUPPLIERS),
                    ),
                    InventoryQuickActionItem(
                      label: 'Gastos',
                      icon: Icons.payments_outlined,
                      onTap: () => Get.toNamed(Routes.OPERATIONAL_EXPENSES),
                    ),
                    InventoryQuickActionItem(
                      label: 'Semana a semana',
                      icon: Icons.insights_outlined,
                      onTap: () => Get.toNamed(Routes.WEEK_SUMMARY),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
