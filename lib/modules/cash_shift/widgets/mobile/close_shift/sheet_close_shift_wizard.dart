import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_sheet_helpers.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_progress_bars.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/close_shift_wizard_step1_mobile_body.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/close_shift_wizard_step2_mobile_body.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/mobile/close_shift/close_shift_wizard_step3_mobile_body.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_bank_reconciliation_body.dart';

/// Wizard de cierre en un solo bottom sheet con stepper (mobile).
class SheetCloseShiftWizard extends StatelessWidget {
  const SheetCloseShiftWizard({super.key});

  @override
  Widget build(BuildContext context) {
    final wizard = CloseCashShiftWizardController.to;
    final maxH = MediaQuery.sizeOf(context).height * 0.9;

    return Obx(() {
      final step = wizard.currentStep.value;

      return RoundedDraggableSheetShell(
        maxHeight: maxH,
        title: 'Cerrar caja',
        titleTrailing: IconButton(
          onPressed: cancelCashShiftCloseFlow,
          icon: const Icon(Icons.close),
          color: AppDesignColors.onSurfaceVariant,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseShiftWizardProgressBars(
                currentStep: step,
                stepCount: wizard.stepCount,
              ),
              const SizedBox(height: 12),
              CloseShiftWizardStepCaption(subtitle: wizard.stepSubtitle),
              const SizedBox(height: 16),
              _stepBody(wizard, step),
            ],
          ),
        ),
        footer: _footer(wizard, step),
      );
    });
  }

  Widget _stepBody(CloseCashShiftWizardController wizard, int step) {
    if (step == 1) {
      return CloseShiftWizardStep1MobileBody(wizard: wizard);
    }
    if (step == 2) {
      return CloseShiftWizardStep2MobileBody(wizard: wizard);
    }
    if (wizard.hasBankReconciliation && step == 3) {
      return CloseShiftWizardBankReconciliationBody(wizard: wizard);
    }
    return CloseShiftWizardStep3MobileBody(wizard: wizard);
  }

  Widget _footer(CloseCashShiftWizardController wizard, int step) {
    if (step == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CloseShiftWizardStep1MobileFooterSummary(),
          PrimaryButton(
            label: 'Continuar al arqueo',
            icon: Icons.arrow_forward,
            onPressed: advanceCashShiftCloseToStep2,
            height: 48,
          ),
        ],
      );
    }
    if (step == 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CloseShiftWizardStep2MobileFooterSummary(),
          cashShiftSheetDualFooter(
            secondaryLabel: 'Volver',
            secondaryIcon: Icons.arrow_back,
            primaryLabel: 'Continuar',
            primaryIcon: Icons.arrow_forward,
            onSecondary: popCashShiftCloseWizardStep,
            onPrimary: advanceCashShiftCloseToStep3,
          ),
        ],
      );
    }
    if (wizard.hasBankReconciliation && step == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CloseShiftWizardBankReconciliationFooterSummary(wizard: wizard),
          cashShiftSheetDualFooter(
            secondaryLabel: 'Volver',
            secondaryIcon: Icons.arrow_back,
            primaryLabel: 'Continuar',
            primaryIcon: Icons.arrow_forward,
            onSecondary: popCashShiftCloseWizardStep,
            onPrimary: advanceCashShiftCloseToConfirmation,
          ),
        ],
      );
    }
    return Obx(
      () => cashShiftSheetDualFooter(
        secondaryLabel: 'Volver',
        secondaryIcon: Icons.arrow_back,
        primaryLabel: 'Cerrar caja',
        primaryIcon: Icons.lock_outline,
        onSecondary: wizard.isClosing.value ? null : popCashShiftCloseWizardStep,
        onPrimary: wizard.confirmed.value && !wizard.isClosing.value
            ? confirmCashShiftClose
            : null,
        isLoading: wizard.isClosing.value,
      ),
    );
  }
}
