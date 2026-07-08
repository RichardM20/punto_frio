import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/daily_lending_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/daily_lending_body_web.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_form/loan_borrower_form_dialog.dart';

class DailyLendingPage extends GetView<DailyLendingController> {
  const DailyLendingPage({super.key});

  Future<void> _openNewBorrower() async {
    final id = await showLoanBorrowerFormDialog();
    if (id != null && id.isNotEmpty) {
      Get.toNamed(Routes.borrowerLoansPath(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final usesWideLayout = PlatformLayout.usesWideLayoutForContext(context);
    return CustomScaffold(
      title: 'Cobra diarios',
      actions: usesWideLayout
          ? [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: SizedBox(
                    height: 40,
                    child: PrimaryButton(
                      label: 'Nuevo deudor',
                      icon: Icons.person_add_alt_1,
                      height: 40,
                      width: 180,
                      onPressed: _openNewBorrower,
                    ),
                  ),
                ),
              ),
            ]
          : null,
      bodyMobile: const DailyLendingBodyMobile(),
      bodyWeb: const DailyLendingBodyWeb(),
      floatingActionButton: usesWideLayout
          ? null
          : FloatingActionButton.extended(
              onPressed: _openNewBorrower,
              backgroundColor: AppDesignColors.primary,
              foregroundColor: AppDesignColors.onPrimary,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Nuevo deudor'),
            ),
    );
  }
}
