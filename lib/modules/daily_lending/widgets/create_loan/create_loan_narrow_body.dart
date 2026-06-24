import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/create_loan_form_fields.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/create_loan_submit_button.dart';

/// Formulario en columna única con scroll + botón fijo al pie (mobile y web estrecho).
class CreateLoanNarrowBody extends GetView<CreateLoanController> {
  const CreateLoanNarrowBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CreateLoanFormFields(controller: controller),
                const SizedBox(height: 20),
                CreateLoanPreviewSection(
                  controller: controller,
                  showSubmitButton: false,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        CreateLoanSubmitButton(controller: controller),
      ],
    );
  }
}
