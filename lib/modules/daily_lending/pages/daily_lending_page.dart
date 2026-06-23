import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/pages/daily_lending_bodies.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_form/loan_borrower_form_dialog.dart';

class DailyLendingPage extends GetView<DailyLendingController> {
  const DailyLendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Cobra diarios',
      bodyMobile: const DailyLendingBodyMobile(),
      bodyWeb: const DailyLendingBodyWeb(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final id = await showLoanBorrowerFormDialog();
          if (id != null && id.isNotEmpty) {
            Get.toNamed(Routes.borrowerLoansPath(id));
          }
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo deudor'),
      ),
    );
  }
}
