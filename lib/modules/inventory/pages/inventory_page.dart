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
      final hasOpenCashShift =
          CashShiftController.to.currentOpenShift.value != null;

      return Scaffold(
        appBar: AppBar(
          title: Obx(
            () => Text(
              BusinessBrandingService.instance.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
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

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InventoryQuickActionsGroup(
                      title: 'Acciones rápidas',
                      actions: inventoryHomePrimaryQuickActions(
                        caps,
                        hasOpenCashShift: hasOpenCashShift,
                      ),
                    ),
                    InventoryQuickActionsGroup(
                      title: 'Otras acciones',
                      actions: inventoryHomeSecondaryQuickActions(caps),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
