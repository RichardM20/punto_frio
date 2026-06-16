import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/cash_shift_sheet_helpers.dart';

class ModalCloseShiftStep3 extends StatefulWidget {
  const ModalCloseShiftStep3({super.key});

  @override
  State<ModalCloseShiftStep3> createState() => _ModalCloseShiftStep3State();
}

class _ModalCloseShiftStep3State extends State<ModalCloseShiftStep3> {
  bool _confirmado = false;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: LayoutService.dialogMaxW(context)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y stepper
            Row(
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
                      Text(
                        'Paso 3 de 3 · Confirmación',
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: const Icon(Icons.close),
                  color: AppDesignColors.onSurfaceVariant,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Resumen en grid (2 columnas)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppDesignColors.divider),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildSummaryItem(
                        'PERÍODO',
                        '16 jun 8:00 a. m. – 10:30 p. m.',
                      ),
                      const SizedBox(width: 40),
                      _buildSummaryItem('CAJA MAYOR', 'Caja Principal'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildSummaryItem('CERRADO POR', 'Ángel'),
                      const SizedBox(width: 40),
                      _buildSummaryItem('TOTAL ESPERADO', r'$ 1.280.000'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildSummaryItem('TOTAL CONTADO', r'$ 1.265.000'),
                      const SizedBox(width: 40),
                      _buildSummaryItem(
                        'DIFERENCIA',
                        r'− $ 15.000',
                        valueColor: AppDesignColors.error,
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  // Notas
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notas:',
                        style: AppDesignTextStyles.semiboldInter13(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppDesignColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Faltaban billetes de 50k en caja auxiliar',
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Checkbox confirmación
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Confirmo el cierre del turno',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurface,
                ),
              ),
              value: _confirmado,
              onChanged: (val) => setState(() => _confirmado = val!),
              activeColor: AppDesignColors.primary,
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 24),

            cashShiftDialogActions(
              secondaryLabel: 'Volver',
              primaryLabel: 'Cerrar caja',
              primaryIcon: Icons.lock_outline,
              onPrimary: _confirmado ? () {} : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, {Color? valueColor}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.semiboldInter11(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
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
