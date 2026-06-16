import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class ModalShiftClosedWeb extends StatelessWidget {
  const ModalShiftClosedWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAlertDialog(
      title: 'Cierre de Caja Exitoso',
      cancelButtonLabel: 'Ver Detalle',
      saveButtonLabel: 'Compartir Cierre (Z)',
      onCancel: () {},
      onSave: () {},
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppDesignColors.successSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle,
              color: AppDesignColors.success,
              size: 36,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'El proceso de arqueo ha finalizado correctamente.',
            style: AppDesignTextStyles.regularInter15(
              AppDesignColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.divider),
            ),
            child: Column(
              children: [
                _buildSummaryRow('Fecha y Hora', 'Oct 24, 2023 • 21:15'),
                const Divider(height: 16),
                _buildSummaryRow(
                  'Diferencia Reportada',
                  r'-$15.000 COP',
                  valueColor: AppDesignColors.error,
                ),
                const Divider(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notas del Cajero',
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
                        '"Faltante menor en base de caja, posiblemente por '
                        'redondeo de vueltas. Arqueo verificado por Admin POS."',
                        style: AppDesignTextStyles.regularInter12(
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
            width: double.infinity,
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
                Icon(Icons.block, color: AppDesignColors.error, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'El terminal de punto de venta se encuentra bloqueado '
                    'hasta el próximo turno operativo.',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'POS PRECISION V4.2.1 • SUCURSAL NORTE',
            style: AppDesignTextStyles.regularInter10(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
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
