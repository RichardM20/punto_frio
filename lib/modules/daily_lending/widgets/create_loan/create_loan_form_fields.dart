import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/actions/open_create_loan_field_help.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/loan_schedule_preview_table.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';
import 'package:punto_frio_donde_angel/modules/financial/controllers/financial_accounts_controller.dart';

enum CreateLoanFormLayout { mobile, web }

ButtonStyle _createLoanSegmentStyle() {
  return SegmentedButton.styleFrom(
    selectedBackgroundColor: AppDesignColors.primary,
    selectedForegroundColor: AppDesignColors.onPrimary,
    foregroundColor: AppDesignColors.onSurface,
    side: const BorderSide(color: AppDesignColors.divider),
    textStyle: AppDesignTextStyles.semiboldInter13(),
  );
}

String _termValueLabel(DailyLoanTermUnit unit) {
  return switch (unit) {
    DailyLoanTermUnit.days => 'Ingrese el número de días',
    DailyLoanTermUnit.weeks => 'Ingrese el número de semanas',
    DailyLoanTermUnit.months => 'Ingrese el número de meses',
  };
}

/// Campos del formulario de nuevo préstamo (compartido mobile/web).
class CreateLoanFormFields extends StatelessWidget {
  const CreateLoanFormFields({
    super.key,
    required this.controller,
    this.layout = CreateLoanFormLayout.mobile,
  });

  final CreateLoanController controller;
  final CreateLoanFormLayout layout;

  @override
  Widget build(BuildContext context) {
    final isWeb = layout == CreateLoanFormLayout.web;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '¿Cómo quieres definir el préstamo?',
          style: AppDesignTextStyles.semiboldInter14(),
        ),
        const SizedBox(height: 8),
        _amountInputModeSegmented(),
        const SizedBox(height: 12),
        Obx(
          () => PriceInputField(
            controller: controller.principalC,
            labelText:
                controller.amountInputMode.value ==
                    DailyLoanAmountInputMode.principal
                ? 'Monto a prestar (COP)'
                : 'Monto total a cobrar (COP)',
            showCurrencyPrefix: false,
          ),
        ),
        Obx(() {
          if (controller.amountInputMode.value !=
              DailyLoanAmountInputMode.totalDue) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Indica cuánto debe pagar en total (capital + interés). '
              'El capital a desembolsar se calcula según el plazo.',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          );
        }),
        Obx(() {
          final isTotalDue =
              controller.amountInputMode.value ==
              DailyLoanAmountInputMode.totalDue;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isTotalDue) ...[
                const SizedBox(height: 12),
                CustomTextField(
                  controller: controller.rateC,
                  labelText: isWeb
                      ? 'Porcentaje interés (%)'
                      : 'Porcentaje de interés (%)',
                  isNumber: true,
                  validator: (_) => null,
                ),
                const SizedBox(height: 12),
              ],
              if (isWeb)
                isTotalDue
                    ? _labeledSegmentGroup(
                        label: 'Unidad de plazo',
                        onInfoTap: openCreateLoanTermUnitHelp,
                        child: _termUnitSegmented(),
                      )
                    : Row(
                        spacing: 8,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _labeledSegmentGroup(
                              label: 'Tipo de interés',
                              onInfoTap: openCreateLoanInterestModeHelp,
                              child: _interestModeSegmented(),
                            ),
                          ),
                          Expanded(
                            child: _labeledSegmentGroup(
                              label: 'Unidad de plazo',
                              onInfoTap: openCreateLoanTermUnitHelp,
                              child: _termUnitSegmented(),
                            ),
                          ),
                        ],
                      )
              else ...[
                if (!isTotalDue)
                  _labeledSegmentGroup(
                    label: 'Tipo de interés',
                    onInfoTap: openCreateLoanInterestModeHelp,
                    child: _interestModeSegmented(),
                  ),
                if (!isTotalDue) const SizedBox(height: 12),
                _labeledSegmentGroup(
                  label: 'Unidad de plazo',
                  onInfoTap: openCreateLoanTermUnitHelp,
                  child: _termUnitSegmented(),
                ),
              ],
            ],
          );
        }),
        const SizedBox(height: 12),
        Obx(
          () => CustomTextField(
            controller: controller.termValueC,
            labelText: _termValueLabel(controller.termUnit.value),
            isNumber: true,
            validator: (_) => null,
          ),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: controller.installmentCountC,
          labelText: 'Número de cuotas',
          isNumber: true,
          validator: (_) => null,
        ),
        const SizedBox(height: 16),
        Text(
          'Cuenta de desembolso',
          style: AppDesignTextStyles.semiboldInter14(),
        ),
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

  Widget _labeledSegmentGroup({
    required String label,
    required Widget child,
    VoidCallback? onInfoTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: AppDesignTextStyles.semiboldInter14()),
            ),
            if (onInfoTap != null)
              IconButton(
                tooltip: 'Más información',
                icon: Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppDesignColors.onSurfaceVariant,
                ),
                onPressed: onInfoTap,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              ),
          ],
        ),
        child,
      ],
    );
  }

  Widget _amountInputModeSegmented() {
    return Obx(
      () => SegmentedButton<DailyLoanAmountInputMode>(
        style: _createLoanSegmentStyle(),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: DailyLoanAmountInputMode.principal,
            label: Text('Por capital'),
          ),
          ButtonSegment(
            value: DailyLoanAmountInputMode.totalDue,
            label: Text('Por total'),
          ),
        ],
        selected: {controller.amountInputMode.value},
        onSelectionChanged: (s) => controller.amountInputMode.value = s.first,
      ),
    );
  }

  Widget _interestModeSegmented() {
    return Obx(
      () => SegmentedButton<DailyLoanInterestMode>(
        style: _createLoanSegmentStyle(),
        showSelectedIcon: false,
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
    );
  }

  Widget _termUnitSegmented() {
    return Obx(
      () => SegmentedButton<DailyLoanTermUnit>(
        style: _createLoanSegmentStyle(),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: DailyLoanTermUnit.days, label: Text('Días')),
          ButtonSegment(value: DailyLoanTermUnit.weeks, label: Text('Semanas')),
          ButtonSegment(value: DailyLoanTermUnit.months, label: Text('Meses')),
        ],
        selected: {controller.termUnit.value},
        onSelectionChanged: (s) => controller.termUnit.value = s.first,
      ),
    );
  }
}

/// Bloque de preview del plan de cuotas.
class CreateLoanPreviewSection extends StatelessWidget {
  const CreateLoanPreviewSection({
    super.key,
    required this.controller,
    this.showSubmitButton = true,
    this.wrapInCard = false,
  });

  final CreateLoanController controller;
  final bool showSubmitButton;
  final bool wrapInCard;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          wrapInCard ? 'Resumen del préstamo' : 'RESUMEN DEL PRÉSTAMO',
          style: wrapInCard
              ? AppDesignTextStyles.boldInter16()
              : AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceVariant,
                ).copyWith(letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final preview = controller.preview.value;
          final isTotalDue =
              controller.amountInputMode.value ==
              DailyLoanAmountInputMode.totalDue;
          if (preview == null) {
            return Text(
              isTotalDue
                  ? 'Completa los datos para ver el total a cobrar y las cuotas.'
                  : 'Completa los datos para ver capital, interés y cuotas.',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            );
          }
          return LoanSchedulePreviewTable(
            preview: preview,
            showInstallmentBadge: wrapInCard,
            hideInterestBreakdown: isTotalDue,
          );
        }),
        if (showSubmitButton) ...[
          const SizedBox(height: 24),
          Obx(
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
          ),
          if (wrapInCard) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: AppDesignColors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Esta acción descontará el capital de la cuenta seleccionada.',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );

    if (!wrapInCard) {
      return DailyLendingSurfaceCard(
        padding: const EdgeInsets.all(16),
        child: content,
      );
    }

    return DailyLendingSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: content,
    );
  }
}
