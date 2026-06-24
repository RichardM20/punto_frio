import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/create_loan_form_fields.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/create_loan_narrow_body.dart';

/// Formulario web: dos columnas (datos | preview).
class CreateLoanBodyWeb extends GetView<CreateLoanController> {
  const CreateLoanBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 900;
        if (!useTwoColumns) {
          return const CreateLoanNarrowBody();
        }

        return SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: LayoutService.formColumnMaxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detalles del crédito',
                      style: AppDesignTextStyles.boldInter18(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Configure las condiciones del nuevo desembolso.',
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CreateLoanFormFields(
                      controller: controller,
                      layout: CreateLoanFormLayout.web,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: CreateLoanPreviewSection(
                  controller: controller,
                  showSubmitButton: true,
                  wrapInCard: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
