import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_step3_meta.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_summary_row.dart';

/// Paso 3 del wizard — confirmación (Stitch mobile 10).
class CloseShiftWizardStep3MobileBody extends StatelessWidget {
  const CloseShiftWizardStep3MobileBody({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CloseShiftWizardStep3Meta(),
        const SizedBox(height: 16),
        _summaryCard(),
        if (wizard.hasBankReconciliation) ...[
          const SizedBox(height: 16),
          _bankCard(),
        ],
        const SizedBox(height: 16),
        _confirmCheckbox(),
      ],
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CloseShiftWizardSummaryRow(
            'Total esperado',
            wizard.totalExpectedCop.toCOP,
            compact: true,
          ),
          CloseShiftWizardSummaryRow(
            'Total contado',
            wizard.totalCountedCop.toCOP,
            compact: true,
          ),
          CloseShiftWizardSummaryRow(
            'Diferencia',
            wizard.totalVarianceCop.toCOP,
            compact: true,
            valueColor: wizard.totalVarianceCop == 0
                ? AppDesignColors.onSuccess
                : AppDesignColors.error,
          ),
          if (wizard.notesText != null) ...[
            const Divider(height: 16),
            Text(
              'Notas',
              style: AppDesignTextStyles.semiboldInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              wizard.notesText!,
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bankCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Conciliación bancaria',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            wizard.bankAccountName,
            style: AppDesignTextStyles.semiboldInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          CloseShiftWizardSummaryRow(
            'Esperado',
            wizard.bankExpectedClosingCop.toCOP,
            compact: true,
          ),
          CloseShiftWizardSummaryRow(
            'Saldo app',
            wizard.bankClosingBalanceCop.toCOP,
            compact: true,
          ),
          CloseShiftWizardSummaryRow(
            'Diferencia',
            wizard.bankVarianceCop.toCOP,
            compact: true,
            valueColor: wizard.bankVarianceCop == 0
                ? AppDesignColors.onSuccess
                : AppDesignColors.error,
          ),
        ],
      ),
    );
  }

  Widget _confirmCheckbox() {
    return Container(
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Obx(
        () => CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Text(
            'Confirmo el cierre del turno',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          subtitle: Text(
            'Esta acción no puede deshacerse.',
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          value: wizard.confirmed.value,
          onChanged: (val) => wizard.confirmed.value = val ?? false,
          activeColor: AppDesignColors.primary,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ),
    );
  }
}
