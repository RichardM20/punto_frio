// lib/screens/cash_shift_open_web.dart
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class CashShiftOpenWeb extends StatelessWidget {
  const CashShiftOpenWeb({
    super.key,
    required this.openedBannerText,
    required this.mainAccountName,
    required this.mainAccountBalanceCop,
    required this.salesTotalCop,
    required this.expensesTotalCop,
    required this.netTotalCop,
    required this.onClosePressed,
    this.isOverdue = false,
  });

  final String openedBannerText;
  final String mainAccountName;
  final int mainAccountBalanceCop;
  final int salesTotalCop;
  final int expensesTotalCop;
  final int netTotalCop;
  final VoidCallback onClosePressed;
  final bool isOverdue;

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
                // Columna izquierda
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner turno abierto
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppDesignColors.successSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: AppDesignColors.onSuccess,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              openedBannerText,
                              style: AppDesignTextStyles.semiboldInter15(
                                AppDesignColors.onSuccess,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Card Caja Mayor (con más detalles web)
                      Container(
                        padding: const EdgeInsets.all(20),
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
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Admin POS',
                                      style: AppDesignTextStyles.regularInter13(
                                        AppDesignColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      mainAccountName,
                                      style: AppDesignTextStyles.semiboldInter15(
                                        AppDesignColors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Sucursal Norte',
                                      style: AppDesignTextStyles.regularInter13(
                                        AppDesignColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppDesignColors.primaryExtraLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'CAJA MAYOR',
                                    style: AppDesignTextStyles.semiboldInter11(
                                      AppDesignColors.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Saldo actual de efectivo',
                                        style: AppDesignTextStyles.regularInter13(
                                          AppDesignColors.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        mainAccountBalanceCop.toCOP,
                                            style: AppDesignTextStyles.semiboldInter16(
                                          AppDesignColors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Row(
                                    children: [
                                      _buildWebStat(label: 'Ventas', amount: salesTotalCop.toCOP, color: AppDesignColors.success),
                                      const SizedBox(width: 16),
                                      _buildWebStat(label: 'Gastos', amount: expensesTotalCop.toCOP, color: AppDesignColors.error),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Neto',
                                    style: AppDesignTextStyles.regularInter13(
                                      AppDesignColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Text(
                                  netTotalCop.toCOP,
                                  style: AppDesignTextStyles.semiboldInter16(
                                    AppDesignColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: 'Cerrar caja',
                              icon: Icons.lock_outline,
                              onPressed: onClosePressed,
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedPrimaryButton(
                              label: 'Ver movimientos del turno',
                              icon: Icons.receipt_long,
                              onPressed: onClosePressed,
                              height: 48,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 24),

                // Columna derecha
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      // Turnos cerrados recientemente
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
                              'Turnos cerrados recientemente',
                              style: AppDesignTextStyles.semiboldInter16(
                                AppDesignColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildClosedTurnTile(
                              date: 'Ayer 10:15 p. m.',
                              badge: 'Cuadrado',
                              badgeColor: AppDesignColors.successSurface,
                              badgeTextColor: AppDesignColors.onSuccess,
                              cajero: 'Cajero: Ángel',
                            ),
                            _buildClosedTurnTile(
                              date: '14 jun',
                              badge: 'Faltante -\$15.000',
                              badgeColor: AppDesignColors.errorSurface,
                              badgeTextColor: AppDesignColors.error,
                              cajero: 'Cajero: Admin',
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: InkWell(
                                onTap: () {},
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    'Ver todo el historial',
                                    style: AppDesignTextStyles.semiboldInter14(
                                      AppDesignColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Recordatorio de cierre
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
                            Text(
                              'Recordatorio de cierre',
                              style: AppDesignTextStyles.semiboldInter16(
                                AppDesignColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Activar notificación',
                                style: AppDesignTextStyles.semiboldInter14(
                                  AppDesignColors.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                'Avisar antes de finalizar el día',
                                style: AppDesignTextStyles.regularInter13(
                                  AppDesignColors.onSurfaceVariant,
                                ),
                              ),
                              value: true,
                              onChanged: (val) {},
                              activeThumbColor: AppDesignColors.primary,
                              dense: true,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: AppDesignColors.onSurfaceVariant,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Hora programada',
                                  style: AppDesignTextStyles.regularInter13(
                                    AppDesignColors.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '10:00 p. m.',
                                  style: AppDesignTextStyles.semiboldInter14(
                                    AppDesignColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppDesignColors.primaryExtraLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: AppDesignColors.primary,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'En el celular: notificación. En web: aviso al entrar.',
                                      style: AppDesignTextStyles.regularInter12(
                                        AppDesignColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Últimas transacciones (web adicional)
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
                            Text(
                              'Últimas transacciones',
                              style: AppDesignTextStyles.semiboldInter16(
                                AppDesignColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildTransactionTile(
                              description: 'Venta POS - Factura #982',
                              time: 'Hace 15 min · Efectivo',
                              amount: r'+$ 125.000',
                              isPositive: true,
                            ),
                            _buildTransactionTile(
                              description: 'Pago de servicios - Agua',
                              time: 'Hace 1 hora · Gasto',
                              amount: r'-$ 32.000',
                              isPositive: false,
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
        ),
      );
  }

  Widget _buildWebStat({required String label, required String amount, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        Text(
          amount,
          style: AppDesignTextStyles.boldInter14(color),
        ),
      ],
    );
  }

  Widget _buildClosedTurnTile({
    required String date,
    required String badge,
    required Color badgeColor,
    required Color badgeTextColor,
    required String cajero,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                Text(
                  cajero,
                  style: AppDesignTextStyles.regularInter12(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badge,
              style: AppDesignTextStyles.semiboldInter11(badgeTextColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile({
    required String description,
    required String time,
    required String amount,
    required bool isPositive,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                Text(
                  time,
                  style: AppDesignTextStyles.regularInter12(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: AppDesignTextStyles.boldInter14(
              isPositive ? AppDesignColors.success : AppDesignColors.error,
            ),
          ),
        ],
      ),
    );
  }
}