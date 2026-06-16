import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

void openSheetCloseShiftStep1() {
  openCashShiftSheet(const SheetCloseShiftStep1());
}

class SheetCloseShiftStep1 extends StatelessWidget {
  const SheetCloseShiftStep1({super.key});

  @override
  Widget build(BuildContext context) {
    final wizard = closeCashShiftWizard;
    final ledger = wizard.ledger;
    final maxH = MediaQuery.sizeOf(context).height * 0.75;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Cerrar caja',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cashShiftWizardStepLabel('Paso 1 de 3 · Resumen'),
            Text(
              'Revisa los movimientos de hoy antes de proceder al conteo físico.',
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            ...ledger.accountLedgers.map(
              (account) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildCuentaResumen(
                  nombre: account.accountName,
                  movimientos: account.lines
                      .map(
                        (line) =>
                            '${line.label}: ${line.signedAmountCop.toCOP}',
                      )
                      .toList(),
                  esperado: account.expectedClosingCop.toCOP,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppDesignColors.primaryExtraLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL ESPERADO',
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                  Text(
                    ledger.totalExpectedClosingCop.toCOP,
                    style: AppDesignTextStyles.extraBoldManrope26(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Cierre #842',
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
      footer: PrimaryButton(
        label: 'Continuar al arqueo',
        icon: Icons.arrow_forward,
        onPressed: advanceCashShiftCloseToStep2,
        height: 48,
      ),
    );
  }

  Widget _buildCuentaResumen({
    required String nombre,
    required List<String> movimientos,
    required String esperado,
  }) {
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
            nombre,
            style: AppDesignTextStyles.boldInter16(AppDesignColors.onSurface),
          ),
          const SizedBox(height: 8),
          ...movimientos.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                item,
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Esperado:',
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
              Text(
                esperado,
                style: AppDesignTextStyles.boldInter16(
                  AppDesignColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
