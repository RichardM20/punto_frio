import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shared/cash_shift_sheet_helpers.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_progress_bars.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_web_named_stepper.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/close_shift_wizard_step1_web_body.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/close_shift_wizard_step2_web_body.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/web/close_shift/close_shift_wizard_step3_web_body.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_bank_reconciliation_body.dart';

/// Wizard de cierre en un solo modal con stepper (web).
class ModalCloseShiftWizard extends StatelessWidget {
  const ModalCloseShiftWizard({super.key});

  @override
  Widget build(BuildContext context) {
    final wizard = closeCashShiftWizard;
    final maxH = MediaQuery.sizeOf(context).height * 0.9;
    return Obx(() {
      final step = wizard.currentStep.value;
      final maxWidth = step >= wizard.confirmationStep ? 640.0 : 720.0;

      return Dialog(
        backgroundColor: AppDesignColors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxH),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cerrar caja',
                            style: AppDesignTextStyles.semiboldInter20(
                              AppDesignColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          CloseShiftWizardStepCaption(
                            subtitle: wizard.stepSubtitle,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: cancelCashShiftCloseFlow,
                      icon: const Icon(Icons.close),
                      color: AppDesignColors.onSurfaceVariant,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (step == 1)
                  CloseShiftWizardProgressBars(
                    currentStep: step,
                    stepCount: wizard.stepCount,
                  )
                else
                  CloseShiftWizardWebNamedStepper(
                    currentStep: step,
                    hasBankReconciliation: wizard.hasBankReconciliation,
                  ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: _stepBody(wizard, step),
                  ),
                ),
                const SizedBox(height: 20),
                _footer(wizard, step),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _stepBody(CloseCashShiftWizardController wizard, int step) {
    if (step == 1) {
      return CloseShiftWizardStep1WebBody(wizard: wizard);
    }
    if (step == 2) {
      return CloseShiftWizardStep2WebBody(wizard: wizard);
    }
    if (wizard.hasBankReconciliation && step == 3) {
      return CloseShiftWizardBankReconciliationBody(wizard: wizard);
    }
    return CloseShiftWizardStep3WebBody(wizard: wizard);
  }

  Widget _footer(CloseCashShiftWizardController wizard, int step) {
    if (step == 1) {
      return cashShiftDialogActions(
        secondaryLabel: 'Cancelar',
        primaryLabel: 'Continuar al arqueo',
        primaryIcon: Icons.arrow_forward,
        onSecondary: cancelCashShiftCloseFlow,
        onPrimary: advanceCashShiftCloseToStep2,
      );
    }
    if (step == 2) {
      return cashShiftDialogActions(
        secondaryLabel: 'Volver',
        secondaryIcon: Icons.arrow_back,
        primaryLabel: 'Continuar',
        primaryIcon: Icons.arrow_forward,
        onSecondary: popCashShiftCloseWizardStep,
        onPrimary: advanceCashShiftCloseToStep3,
      );
    }
    if (wizard.hasBankReconciliation && step == 3) {
      return cashShiftDialogActions(
        secondaryLabel: 'Volver',
        secondaryIcon: Icons.arrow_back,
        primaryLabel: 'Continuar',
        primaryIcon: Icons.arrow_forward,
        onSecondary: popCashShiftCloseWizardStep,
        onPrimary: advanceCashShiftCloseToConfirmation,
      );
    }
    return Obx(
      () => cashShiftDialogActions(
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
