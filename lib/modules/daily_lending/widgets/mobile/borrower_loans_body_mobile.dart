import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/borrower_loans_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_form/loan_borrower_form_dialog.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_loans/loans_list.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_profile/borrower_profile_header_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_loading_view.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_section_header.dart';

/// Cuerpo mobile: cabecera del deudor + lista de préstamos.
class BorrowerLoansBodyMobile extends GetView<BorrowerLoansController> {
  const BorrowerLoansBodyMobile({super.key});

  Future<void> _editBorrower() async {
    await showLoanBorrowerFormDialog(borrowerId: controller.borrowerId);
    await controller.refreshBorrower();
  }

  void _openCreateLoan() {
    Get.toNamed(Routes.createDailyLoanPath(controller.borrowerId));
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value) {
        return const LoanDetailLoadingView(compact: true);
      }
      final borrower = controller.borrower.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (borrower != null) ...[
            BorrowerProfileHeaderCard(
              borrower: borrower,
              activeBalanceCop: controller.totalRemainingCop,
              activeLoanCount: controller.activeLoanCount,
              onEdit: _editBorrower,
            ),
            const SizedBox(height: 12),
          ],
          const DailyLendingSectionHeader(title: 'Historial de préstamos'),
          Expanded(child: LoansList(compact: true, onCreateLoan: _openCreateLoan)),
        ],
      );
    });
  }
}
