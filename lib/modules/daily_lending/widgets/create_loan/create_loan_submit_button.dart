import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';

/// Botón de envío del formulario de nuevo préstamo.
class CreateLoanSubmitButton extends StatelessWidget {
  const CreateLoanSubmitButton({super.key, required this.controller});

  final CreateLoanController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PrimaryButton(
        label: 'Crear préstamo y desembolsar',
        icon: Icons.account_balance_wallet_outlined,
        isLoading: controller.isSubmitting.value,
        color: AppDesignColors.primary,
        onPressed: () async {
          final loanId = await controller.submit();
          if (loanId != null) {
            Get.offNamed(Routes.dailyLoanDetailPath(loanId));
          }
        },
      ),
    );
  }
}
