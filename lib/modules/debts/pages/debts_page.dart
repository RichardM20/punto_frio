import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debts_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_list_item_card.dart';

/// Listado de deudas con filtro y acceso al detalle.
class DebtsPage extends GetView<DebtsController> {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deudores')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: CustomTextField(
              controller: controller.searchController,
              label: 'Buscar por deudor',
              icon: Icons.search,
              validator: (_) => null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Todos'),
                    selected: controller.filter.value == DebtListFilter.all,
                    onSelected: (_) =>
                        controller.filter.value = DebtListFilter.all,
                  ),
                  ChoiceChip(
                    label: const Text('Con saldo'),
                    selected: controller.filter.value == DebtListFilter.open,
                    onSelected: (_) =>
                        controller.filter.value = DebtListFilter.open,
                  ),
                  ChoiceChip(
                    label: const Text('Pagados'),
                    selected: controller.filter.value == DebtListFilter.paid,
                    onSelected: (_) =>
                        controller.filter.value = DebtListFilter.paid,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.debtList.isEmpty) {
                return const Center(child: Text('No hay deudas registradas.'));
              }
              final list = controller.visibleDebts;
              if (list.isEmpty) {
                return const Center(child: Text('Sin resultados.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final debt = list[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: DebtListItemCard(
                      debt: debt,
                      onTap: () => Get.toNamed(Routes.debtDetailPath(debt.id)),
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
