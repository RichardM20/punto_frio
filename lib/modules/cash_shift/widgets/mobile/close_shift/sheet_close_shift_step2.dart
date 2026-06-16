import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

void openSheetCloseShiftStep2() {
  openCashShiftSheet(const SheetCloseShiftStep2());
}

class SheetCloseShiftStep2 extends StatelessWidget {
  const SheetCloseShiftStep2({super.key});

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
            cashShiftWizardStepLabel('Paso 2 de 3 · Arqueo'),
            Text(
              'Ingresa el dinero físico encontrado en cada caja.',
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            ...wizard.ledger.accountLedgers.map((account) {
              final variance = wizard.varianceFor(account.accountId);
              final isError = variance != 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildCuentaArqueo(
                  nombre: account.accountName,
                  badgeText: wizard.varianceBadgeLabel(account.accountId),
                  badgeColor: isError
                      ? AppDesignColors.errorSurface
                      : AppDesignColors.successSurface,
                  badgeTextColor: isError
                      ? AppDesignColors.error
                      : AppDesignColors.onSuccess,
                  esperado: wizard.expectedFor(account.accountId).toCOP,
                  contadoController:
                      wizard.countedControllers[account.accountId]!,
                  isError: isError,
                ),
              );
            }),
            const SizedBox(height: 20),
            CustomTextField(
              controller: wizard.notesController,
              labelText: 'Notas (obligatorio si hay diferencia)',
              hintText: 'Explica la diferencia en el arqueo...',
              maxLines: 3,
              validator: (_) => null,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppDesignColors.errorSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppDesignColors.error.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Diferencia total:',
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  Text(
                    wizard.totalVarianceCop.toCOP,
                    style: AppDesignTextStyles.extraBoldManrope22(
                      AppDesignColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      footer: cashShiftSheetDualFooter(
        secondaryLabel: 'Volver',
        primaryLabel: 'Continuar',
        primaryIcon: Icons.arrow_forward,
        onSecondary: popCashShiftCloseWizardStep,
        onPrimary: advanceCashShiftCloseToStep3,
      ),
    );
  }

  Widget _buildCuentaArqueo({
    required String nombre,
    required String badgeText,
    required Color badgeColor,
    required Color badgeTextColor,
    required String esperado,
    required TextEditingController contadoController,
    bool isError = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError ? AppDesignColors.error : AppDesignColors.divider,
          width: isError ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                nombre,
                style: AppDesignTextStyles.boldInter16(
                  AppDesignColors.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: AppDesignTextStyles.semiboldInter11(badgeTextColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Esperado: $esperado',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          PriceInputField(
            controller: contadoController,
            labelText: 'Contado (COP)',
            validator: (_) => null,
          ),
        ],
      ),
    );
  }
}
