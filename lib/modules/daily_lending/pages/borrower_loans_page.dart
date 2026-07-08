import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/borrower_loans_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/borrower_loans_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/borrower_loans_body_web.dart';

class BorrowerLoansPage extends GetView<BorrowerLoansController> {
  const BorrowerLoansPage({super.key});

  void _openCreateLoan() {
    Get.toNamed(Routes.createDailyLoanPath(controller.borrowerId));
  }

  @override
  Widget build(BuildContext context) {
    final usesWideLayout = PlatformLayout.usesWideLayoutForContext(context);
    return Obx(
      () => CustomScaffold(
        title: controller.borrower.value?.fullName ?? 'Deudor',
        actions: [
          if (usesWideLayout)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: SizedBox(
                  height: 40,
                  child: PrimaryButton(
                    label: 'Nuevo préstamo',
                    icon: Icons.add,
                    height: 40,
                    width: 170,
                    onPressed: _openCreateLoan,
                  ),
                ),
              ),
            ),
        ],
        bodyMobile: const BorrowerLoansBodyMobile(),
        bodyWeb: const BorrowerLoansBodyWeb(),
        floatingActionButton: usesWideLayout
            ? null
            : FloatingActionButton.extended(
                onPressed: _openCreateLoan,
                backgroundColor: AppDesignColors.primary,
                foregroundColor: AppDesignColors.onPrimary,
                icon: const Icon(Icons.add),
                label: const Text('Nuevo préstamo'),
              ),
      ),
    );
  }
}
