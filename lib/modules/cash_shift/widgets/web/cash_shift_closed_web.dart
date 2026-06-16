// lib/screens/cash_shift_closed_web.dart
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import 'package:punto_frio_donde_angel/data/data.dart';

class CashShiftClosedWeb extends StatelessWidget {
  const CashShiftClosedWeb({
    super.key,
    this.lastClosedAt,
    this.lastClosedBalanceCop,
    required this.closedShifts,
    required this.onOpenPressed,
  });

  final DateTime? lastClosedAt;
  final int? lastClosedBalanceCop;
  final List<CashShiftModel> closedShifts;
  final VoidCallback onOpenPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Columna izquierda: estado caja cerrada + última caja mayor
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // Card de caja cerrada (similar a mobile)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppDesignColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppDesignColors.onSurface04,
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Icono candado
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppDesignColors.primaryExtraLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.lock_outline,
                              color: AppDesignColors.primary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Caja cerrada',
                            style: AppDesignTextStyles.semiboldInter20(
                              AppDesignColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'El turno actual se encuentra cerrado. Inicia un nuevo turno para registrar ventas.',
                            style: AppDesignTextStyles.regularInter14(
                              AppDesignColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppDesignColors.primaryExtraLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'ÚLTIMO CIERRE',
                                  style: AppDesignTextStyles.semiboldInter12(
                                    AppDesignColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lastClosedAt != null
                                      ? formatShortDateTime(lastClosedAt!)
                                      : 'Sin cierres previos',
                                  style: AppDesignTextStyles.semiboldInter12(
                                    AppDesignColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lastClosedBalanceCop != null
                                      ? 'Saldo final: ${lastClosedBalanceCop!.toCOP}'
                                      : 'Saldo final: —',
                                  style: AppDesignTextStyles.semiboldInter12(
                                    AppDesignColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: 'Abrir caja',
                            icon: Icons.lock_open,
                            onPressed: onOpenPressed,
                            height: 48,
                          ),
                          const SizedBox(height: 16),
                          // Caja Mayor (solo web según referencia)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppDesignColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppDesignColors.divider,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Caja Mayor',
                                      style:
                                          AppDesignTextStyles.semiboldInter12(
                                            AppDesignColors.primaryDark,
                                          ),
                                    ),
                                    Text(
                                      'Base disponible para nuevos turnos',
                                      style: AppDesignTextStyles.regularInter14(
                                        AppDesignColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  r'$4.250.000',
                                  style: AppDesignTextStyles.extraBoldManrope22(
                                    AppDesignColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),

              // Columna derecha: Historial de turnos (más detallado)
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppDesignColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppDesignColors.onSurface04,
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Historial de turnos',
                            style: AppDesignTextStyles.semiboldInter14(
                              AppDesignColors.onSurface,
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                'Ver todo',
                                style: AppDesignTextStyles.semiboldInter14(
                                  AppDesignColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Lista más detallada (con cajero y diferencia)
                      _buildWebHistoryTile(
                        date: '15 jun, 2024',
                        badge: 'CUADRADO',
                        badgeColor: AppDesignColors.successSurface,
                        badgeTextColor: AppDesignColors.onSuccess,
                        amount: r'$0',
                        cajero: 'Cajero: Juan Pérez',
                        diferencia: 'Diferencia: -\$0',
                      ),
                      _buildWebHistoryTile(
                        date: '14 jun, 2024',
                        badge: 'FALTANTE',
                        badgeColor: AppDesignColors.errorSurface,
                        badgeTextColor: AppDesignColors.error,
                        amount: r'−$15.000',
                        cajero: 'Cajero: Juan Pérez',
                        diferencia: 'Diferencia: -\$15.000',
                      ),
                      _buildWebHistoryTile(
                        date: '13 jun, 2024',
                        badge: 'CUADRADO',
                        badgeColor: AppDesignColors.successSurface,
                        badgeTextColor: AppDesignColors.onSuccess,
                        amount: r'$0',
                        cajero: 'Cajero: Juan Pérez',
                        diferencia: 'Diferencia: -\$0',
                      ),
                      _buildWebHistoryTile(
                        date: '12 jun, 2024',
                        badge: 'SOBRANTE',
                        badgeColor: AppDesignColors.warningSurface,
                        badgeTextColor: AppDesignColors.onWarning,
                        amount: r'+$2.450',
                        cajero: 'Cajero: María López',
                        diferencia: 'Diferencia: +\$2.450',
                      ),
                      _buildWebHistoryTile(
                        date: '11 jun, 2024',
                        badge: 'CUADRADO',
                        badgeColor: AppDesignColors.successSurface,
                        badgeTextColor: AppDesignColors.onSuccess,
                        amount: r'$0',
                        cajero: 'Cajero: María López',
                        diferencia: 'Diferencia: -\$0',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWebHistoryTile({
    required String date,
    required String badge,
    required Color badgeColor,
    required Color badgeTextColor,
    required String amount,
    required String cajero,
    required String diferencia,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: AppDesignTextStyles.semiboldInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cajero,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  diferencia,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: AppDesignTextStyles.semiboldInter11(badgeTextColor),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                amount,
                style: AppDesignTextStyles.semiboldInter14(
                  badge == 'FALTANTE'
                      ? AppDesignColors.error
                      : badge == 'SOBRANTE'
                      ? AppDesignColors.onWarning
                      : AppDesignColors.onSuccess,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
