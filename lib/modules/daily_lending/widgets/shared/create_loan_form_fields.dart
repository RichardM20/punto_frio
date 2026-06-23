import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_schedule/loan_schedule_preview_table.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

/// Campos del formulario de nuevo préstamo (compartido mobile/web).
class CreateLoanFormFields extends StatelessWidget {
  const CreateLoanFormFields({super.key, required this.controller});

  final CreateLoanController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PriceInputField(
          controller: controller.principalC,
          labelText: 'Monto a prestar (COP)',
          showCurrencyPrefix: false,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: controller.rateC,
          label: 'Porcentaje de interés (%)',
          isNumber: true,
          validator: (_) => null,
        ),
        const SizedBox(height: 12),
        Obx(
          () => SegmentedButton<DailyLoanInterestMode>(
            segments: const [
              ButtonSegment(
                value: DailyLoanInterestMode.fixed,
                label: Text('Fijo'),
              ),
              ButtonSegment(
                value: DailyLoanInterestMode.variable,
                label: Text('Variable'),
              ),
            ],
            selected: {controller.interestMode.value},
            onSelectionChanged: (s) => controller.interestMode.value = s.first,
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => SegmentedButton<DailyLoanTermUnit>(
            segments: const [
              ButtonSegment(
                value: DailyLoanTermUnit.days,
                label: Text('Días'),
              ),
              ButtonSegment(
                value: DailyLoanTermUnit.months,
                label: Text('Meses'),
              ),
            ],
            selected: {controller.termUnit.value},
            onSelectionChanged: (s) => controller.termUnit.value = s.first,
          ),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: controller.termValueC,
          label: 'Cantidad (días o meses)',
          isNumber: true,
          validator: (_) => null,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: controller.installmentCountC,
          label: 'Número de cuotas',
          isNumber: true,
          validator: (_) => null,
        ),
        const SizedBox(height: 16),
        Text('Cuenta de desembolso', style: AppDesignTextStyles.semiboldInter14()),
        const SizedBox(height: 8),
        Obx(() {
          final accounts = FinancialAccountsController.to.accounts;
          return CustomDropdownHideUnderline<FinancialAccountModel>(
            initialValue: controller.selectedAccount.value,
            hintText: 'Selecciona cuenta',
            showDecorationLabel: false,
            items: accounts
                .map(
                  (a) => DropdownMenuItem(
                    value: a,
                    child: Text('${a.name} · ${a.currentBalance.toCOP}'),
                  ),
                )
                .toList(),
            onChanged: (a) => controller.selectedAccount.value = a,
          );
        }),
      ],
    );
  }
}

/// Bloque de preview del plan de cuotas.
class CreateLoanPreviewSection extends StatelessWidget {
  const CreateLoanPreviewSection({super.key, required this.controller});

  final CreateLoanController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Resumen del préstamo', style: AppDesignTextStyles.boldInter16()),
        const SizedBox(height: 8),
        Obx(() {
          final preview = controller.preview.value;
          if (preview == null) {
            return Text(
              'Completa los datos para ver capital, interés y cuotas.',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            );
          }
          return LoanSchedulePreviewTable(preview: preview);
        }),
        const SizedBox(height: 24),
        Obx(
          () => PrimaryButton(
            label: 'Crear préstamo y desembolsar',
            icon: Icons.check,
            isLoading: controller.isSubmitting.value,
            color: AppDesignColors.primary,
            onPressed: () async {
              final loanId = await controller.submit();
              if (loanId != null) {
                Get.offNamed(Routes.dailyLoanDetailPath(loanId));
              }
            },
          ),
        ),
      ],
    );
  }
}
