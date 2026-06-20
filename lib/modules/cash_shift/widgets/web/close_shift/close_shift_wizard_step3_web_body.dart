import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_step3_meta.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/close_shift/close_shift_wizard_summary_row.dart';

/// Paso 3 del wizard — confirmación en grid (Stitch web 10).
class CloseShiftWizardStep3WebBody extends StatelessWidget {
  const CloseShiftWizardStep3WebBody({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CloseShiftWizardStep3Meta(
          layout: CloseShiftWizardStep3MetaLayout.webGrid,
        ),
        const SizedBox(height: 20),
        _summaryCard(),
        if (wizard.hasBankReconciliation) ...[
          const SizedBox(height: 20),
          _bankCard(),
        ],
        const SizedBox(height: 20),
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
        children: [
          CloseShiftWizardSummaryRow(
            'Total esperado',
            wizard.totalExpectedCop.toCOP,
            largeValue: true,
          ),
          const Divider(height: 20),
          CloseShiftWizardSummaryRow(
            'Total contado',
            wizard.totalCountedCop.toCOP,
            largeValue: true,
          ),
          const Divider(height: 20),
          CloseShiftWizardSummaryRow(
            'Diferencia',
            wizard.totalVarianceCop.toCOP,
            largeValue: true,
            emphasize: true,
            valueColor: wizard.totalVarianceCop == 0
                ? AppDesignColors.onSuccess
                : AppDesignColors.error,
          ),
          if (wizard.notesText != null) ...[
            const Divider(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Conciliación bancaria — ${wizard.bankAccountName}',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
          ),
          const Divider(height: 20),
          CloseShiftWizardSummaryRow(
            'Esperado al cierre',
            wizard.bankExpectedClosingCop.toCOP,
            largeValue: true,
          ),
          const Divider(height: 20),
          CloseShiftWizardSummaryRow(
            'Saldo según app',
            wizard.bankClosingBalanceCop.toCOP,
            largeValue: true,
          ),
          const Divider(height: 20),
          CloseShiftWizardSummaryRow(
            'Diferencia',
            wizard.bankVarianceCop.toCOP,
            largeValue: true,
            emphasize: true,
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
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
