import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/operational_expenses_list_controller.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/widgets/supplier_period_filter_row.dart';

/// Listado de gastos operativos con filtro por periodo.
class OperationalExpensesPage extends GetView<OperationalExpensesListController> {
  const OperationalExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos operativos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
      ),
      body: ResponsivePageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Obx(
                () => SupplierPeriodFilterRow(
                  current: controller.periodFilter.value,
                  onChanged: (v) async => controller.changePeriod(v),
                ),
              ),
            ),
            Obx(
              () => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total del periodo',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.periodTotalCop.toCOP,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                final list = controller.expenses;
                if (list.isEmpty) {
                  return const Center(
                    child: Text('No hay gastos en este periodo.'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final e = list[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          e.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${e.category.label} · '
                          '${DateFormat.yMMMd(locale).format(e.expenseDate)} · '
                          '${e.financialAccountName}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          e.amountCop.toCOP,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.OPERATIONAL_EXPENSE_REGISTER),
        icon: const Icon(Icons.add),
        label: const Text('Registrar gasto'),
      ),
    );
  }
}
