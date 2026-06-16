import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

void openSheetShiftClosedMobile() {
  openCashShiftSheet(const SheetShiftClosedMobile());
}

class SheetShiftClosedMobile extends StatelessWidget {
  const SheetShiftClosedMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Cierre de caja',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppDesignColors.successSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                color: AppDesignColors.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'El proceso de cierre se ha completado correctamente.',
              style: AppDesignTextStyles.regularInter16(
                AppDesignColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppDesignColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppDesignColors.divider),
              ),
              child: Column(
                children: [
                  _buildSummaryRow('Cierre', '16 Jun 2024, 10:30 PM'),
                  const Divider(height: 16),
                  _buildSummaryRow(
                    'Diferencia',
                    r'$ -15.000',
                    valueColor: AppDesignColors.error,
                  ),
                  const Divider(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NOTAS DEL CAJERO',
                        style: AppDesignTextStyles.semiboldInter11(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppDesignColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '"Faltaron billetes de baja denominación en la caja principal #001"',
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppDesignColors.errorSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppDesignColors.error.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.block,
                    color: AppDesignColors.error,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'El sistema ha sido bloqueado para nuevas ventas.',
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Exportar Reporte (PDF)',
              icon: Icons.picture_as_pdf,
              onPressed: () {},
              height: 48,
            ),
            const SizedBox(height: 12),
            OutlinedPrimaryButton(
              label: 'Ver Historial de Arqueos',
              icon: Icons.history,
              onPressed: () {},
              height: 48,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: AppDesignTextStyles.boldInter14(
            valueColor ?? AppDesignColors.onSurface,
          ),
        ),
      ],
    );
  }
}
