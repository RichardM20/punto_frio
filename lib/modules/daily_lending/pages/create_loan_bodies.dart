import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/create_loan_form_fields.dart';

/// Formulario mobile en columna única con scroll.
class CreateLoanBodyMobile extends GetView<CreateLoanController> {
  const CreateLoanBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CreateLoanFormFields(controller: controller),
          const SizedBox(height: 20),
          CreateLoanPreviewSection(controller: controller),
        ],
      ),
    );
  }
}

/// Formulario web: dos columnas (datos | preview).
class CreateLoanBodyWeb extends GetView<CreateLoanController> {
  const CreateLoanBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 900;
        if (!useTwoColumns) {
          return const CreateLoanBodyMobile();
        }

        return SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: LayoutService.formColumnMaxWidth,
                child: CreateLoanFormFields(controller: controller),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: CreateLoanPreviewSection(controller: controller),
              ),
            ],
          ),
        );
      },
    );
  }
}
