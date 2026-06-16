// lib/screens/reporte_z_preview_mobile.dart
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class ReporteZPreviewMobile extends StatelessWidget {
  const ReporteZPreviewMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header del reporte
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppDesignColors.onSurface04,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Negocio',
                  style: AppDesignTextStyles.semiboldInter18(
                    AppDesignColors.onSurface,
                  ),
                ),
                Text(
                  '16 jun 2026',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Período del turno
          _buildSectionTitle('PERÍODO DEL TURNO'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.divider),
            ),
            child: Column(
              children: [
                _buildDetailRow('Apertura', '16 jun, 8:00 a. m.'),
                _buildDetailRow('Cierre', '16 jun, 10:30 p. m.'),
                _buildDetailRow('Usuario', '🟢 Ángel'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Ventas del turno
          _buildSectionTitle('VENTAS DEL TURNO'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.divider),
            ),
            child: Column(
              children: [
                _buildDetailRow('Total', r'$450.000'),
                const Divider(height: 16),
                _buildDetailRow('Efectivo Caja Principal', r'$400.000'),
                _buildDetailRow('Banco', r'$50.000'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Otros movimientos
          _buildSectionTitle('OTROS MOVIMIENTOS'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.divider),
            ),
            child: Column(
              children: [
                _buildDetailRow(
                  'Gastos',
                  r'-$32.000',
                  valueColor: AppDesignColors.error,
                ),
                _buildDetailRow('Compras', r'$0'),
                _buildDetailRow('Transferencias', r'$0'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Arqueo
          _buildSectionTitle('ARQUEO'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.divider),
            ),
            child: Column(
              children: [
                _buildArqueoRow(
                  cuenta: 'Caja Ppal.',
                  esperado: r'$1.218.000',
                  contado: r'$1.218.000',
                  diferencia: r'$0',
                  badge: 'CUADRA',
                  badgeColor: AppDesignColors.successSurface,
                  badgeTextColor: AppDesignColors.onSuccess,
                ),
                const Divider(height: 16),
                _buildArqueoRow(
                  cuenta: 'Caja aux.',
                  esperado: r'$50.000',
                  contado: r'$35.000',
                  diferencia: r'-$15.000',
                  badge: 'FALTANTE',
                  badgeColor: AppDesignColors.errorSurface,
                  badgeTextColor: AppDesignColors.error,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Total en caja principal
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
                  'TOTAL EN CAJA PRINCIPAL',
                  style: AppDesignTextStyles.semiboldInter14(
                    AppDesignColors.primaryDark,
                  ),
                ),
                Text(
                  r'$1.218.000',
                  style: AppDesignTextStyles.extraBoldManrope22(
                    AppDesignColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Descargar PDF',
                  icon: Icons.download,
                  onPressed: () {},
                  height: 48,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedPrimaryButton(
                  label: 'Compartir',
                  icon: Icons.share,
                  onPressed: () {},
                  height: 48,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: AppDesignTextStyles.semiboldInter13(
          AppDesignColors.onSurfaceVariant,
        ).copyWith(letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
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
            style: AppDesignTextStyles.semiboldInter14(
              valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArqueoRow({
    required String cuenta,
    required String esperado,
    required String contado,
    required String diferencia,
    required String badge,
    required Color badgeColor,
    required Color badgeTextColor,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                cuenta,
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                esperado,
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Text(
                contado,
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: AppDesignTextStyles.semiboldInter11(
                        badgeTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    diferencia,
                    style: AppDesignTextStyles.semiboldInter14(badgeTextColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
