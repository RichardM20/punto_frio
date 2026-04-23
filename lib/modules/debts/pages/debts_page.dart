import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/debts_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debt_list_item_card.dart';

class FilterChipItem {
  final String label;
  final DebtListFilter value;

  FilterChipItem({required this.label, required this.value});
}

final listFilters = [
  FilterChipItem(label: 'Todos', value: DebtListFilter.all),
  FilterChipItem(label: 'Con saldo', value: DebtListFilter.open),
  FilterChipItem(label: 'Pagados', value: DebtListFilter.paid),
];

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
          SizedBox(height: 12),

          Container(
            width: double.maxFinite,
            height: 40,
            constraints: BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final label = listFilters[index].label;
                final value = listFilters[index].value;
                return Obx(() {
                  final isSelected = controller.filter.value == value;
                  return GestureDetector(
                    onTap: () => controller.filter.value = value,
                    child: AnimatedContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      duration: const Duration(milliseconds: 450),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                        color: isSelected
                            ? Colors.indigo
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                });
              },
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemCount: listFilters.length,
            ),
          ),
          SizedBox(height: 25),

          Container(
            margin: EdgeInsets.symmetric(horizontal: 16),
            width: double.maxFinite,
            child: Text(
              "Deudores activos",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
            ),
          ),
          SizedBox(height: 12),

          Expanded(
            child: Obx(() {
              if (controller.debtList.isEmpty) {
                return const Center(child: Text('No hay deudas registradas.'));
              }
              final list = controller.visibleDebts;
              if (list.isEmpty) {
                return const Center(child: Text('Sin resultados.'));
              }
              return ListView.separated(
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ).copyWith(bottom: 140),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final debt = list[i];
                  return DebtListItemCard(
                    debt: debt,
                    onTap: () => Get.toNamed(Routes.debtDetailPath(debt.id)),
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
