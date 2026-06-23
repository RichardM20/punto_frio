import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/borrower_loans_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/pages/borrower_loans_bodies.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_form/loan_borrower_form_dialog.dart';

class BorrowerLoansPage extends GetView<BorrowerLoansController> {
  const BorrowerLoansPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => CustomScaffold(
        title: controller.borrower.value?.fullName ?? 'Deudor',
        actions: [
          IconButton(
            tooltip: 'Editar deudor',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await showLoanBorrowerFormDialog(
                borrowerId: controller.borrowerId,
              );
              await controller.refreshBorrower();
            },
          ),
        ],
        bodyMobile: const BorrowerLoansBodyMobile(),
        bodyWeb: const BorrowerLoansBodyWeb(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () =>
              Get.toNamed(Routes.createDailyLoanPath(controller.borrowerId)),
          icon: const Icon(Icons.add),
          label: const Text('Nuevo préstamo'),
        ),
      ),
    );
  }
}
