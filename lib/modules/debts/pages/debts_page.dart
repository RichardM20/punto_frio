import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Listado de deudores con saldo (búsqueda global). El filtro por estado está en [DebtorDebtsPage].
class DebtsPage extends GetView<DebtsController> {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deudores')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ).copyWith(top: 16),
            child: CustomTextField(
              controller: controller.searchController,
              label: 'Buscar por deudor',
              icon: Icons.search,
              validator: (_) => null,
            ),
          ),
          SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Builder(
              builder: (context) {
                return Obx(() {
                  final total = controller.visibleOpenRemainingTotalCop;
                  final theme = Theme.of(context);
                  return Material(
                    color: theme.colorScheme.surfaceContainerLowest,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Saldo total pendiente',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  total.toCOP,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          SizedBox(height: 20),

          Container(
            margin: EdgeInsets.symmetric(horizontal: 16),
            width: double.maxFinite,
            child: Text(
              'Deudores con saldo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
            ),
          ),
          SizedBox(height: 12),

          Expanded(
            child: Obx(() {
              if (controller.debtList.isEmpty) {
                return const Center(child: Text('No hay deudas registradas.'));
              }
              final groups = controller.visibleDebtorGroups;
              if (groups.isEmpty) {
                return const Center(
                  child: Text('Ningún deudor con saldo pendiente.'),
                );
              }
              return ListView.separated(
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ).copyWith(bottom: 140),
                itemCount: groups.length,
                itemBuilder: (context, i) {
                  final group = groups[i];
                  return DebtorDebtGroupCard(
                    group: group,
                    onTap: () => Get.toNamed<void>(
                      Routes.debtorDebtsPath(group.debtorId),
                      parameters: {'debtorId': group.debtorId},
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.DEBT_CREATE),
        label: const Text('Nuevo fiado'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
