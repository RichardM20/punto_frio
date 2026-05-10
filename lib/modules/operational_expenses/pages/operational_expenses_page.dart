import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/controllers/operational_expenses_list_controller.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/widgets/register_operational_expense_sheet.dart';

/// Listado de gastos operativos con filtro por periodo.
class OperationalExpensesPage
    extends GetView<OperationalExpensesListController> {
  const OperationalExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos operativos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
      ),
      body: ResponsivePageWidth(
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: PeriodSelector(
                  onPeriodChanged: (range) =>
                      controller.loadRange(range: range),
                ),
              ),
              PeriodStatTile(
                label: 'Gastos totales',
                amountCop: controller.periodTotalCop.value,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Obx(() {
                  if (controller.loading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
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
                            e.category.label,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),

                              LabeledRichText(
                                label: 'Cuenta: ',
                                value: e.financialAccountName,
                              ),
                              Text(
                                formatShortDateWithDayNameEs(e.expenseDate),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          trailing: Text(
                            e.amountCop.toCOP,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.red,
                              fontSize: 16,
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openRegisterOperationalExpenseSheet,
        icon: const Icon(Icons.add),
        label: const Text('Registrar gasto'),
      ),
    );
  }
}
