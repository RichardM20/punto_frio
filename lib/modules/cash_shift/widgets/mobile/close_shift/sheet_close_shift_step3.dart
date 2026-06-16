import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

void openSheetCloseShiftStep3() {
  openCashShiftSheet(const SheetCloseShiftStep3());
}

class SheetCloseShiftStep3 extends StatelessWidget {
  const SheetCloseShiftStep3({super.key});

  @override
  Widget build(BuildContext context) {
    final wizard = closeCashShiftWizard;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Cerrar caja',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cashShiftWizardStepLabel('Paso 3 de 3 · Confirmación'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppDesignColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppDesignColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryRow('Total esperado', wizard.totalExpectedCop.toCOP),
                  _buildSummaryRow('Total contado', wizard.totalCountedCop.toCOP),
                  _buildSummaryRow(
                    'Diferencia',
                    wizard.totalVarianceCop.toCOP,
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
            ),
            const SizedBox(height: 20),
            Obx(
              () => CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Confirmo el cierre del turno',
                  style: AppDesignTextStyles.regularInter14(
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
          ],
        ),
      ),
      footer: Obx(
        () => cashShiftSheetDualFooter(
          secondaryLabel: 'Volver',
          primaryLabel: 'Cerrar caja',
          primaryIcon: Icons.lock_outline,
          onSecondary: popCashShiftCloseWizardStep,
          onPrimary: wizard.confirmed.value ? confirmCashShiftClose : null,
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppDesignTextStyles.semiboldInter14(
              valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
