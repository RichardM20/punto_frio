// lib/screens/cash_shift_open_mobile.dart
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class CashShiftOpenMobile extends StatelessWidget {
  const CashShiftOpenMobile({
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
    return SingleChildScrollView(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner turno abierto
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isOverdue
                    ? AppDesignColors.warningSurface
                    : AppDesignColors.successSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    isOverdue ? Icons.warning_amber_outlined : Icons.check_circle_outline,
                    color: isOverdue
                        ? AppDesignColors.onWarning
                        : AppDesignColors.onSuccess,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      openedBannerText,
                      style: AppDesignTextStyles.semiboldInter14(
                        isOverdue
                            ? AppDesignColors.onWarning
                            : AppDesignColors.onSuccess,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Card Caja Mayor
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
                      Text(
                        'CAJA MAYOR',
                        style: AppDesignTextStyles.semiboldInter11(
                          AppDesignColors.primaryDark,
                        ).copyWith(letterSpacing: 0.5),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppDesignColors.primaryExtraLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          mainAccountName,
                          style: AppDesignTextStyles.semiboldInter11(
                            AppDesignColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saldo actual en caja',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    mainAccountBalanceCop.toCOP,
                    style: AppDesignTextStyles.extraBoldManrope26(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Chips de Ventas, Gastos, Neto
            Row(
              children: [
                _buildStatChip(
                  label: 'Ventas',
                  amount: salesTotalCop.toCOP,
                  color: AppDesignColors.success,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  label: 'Gastos',
                  amount: expensesTotalCop.toCOP,
                  color: AppDesignColors.error,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  label: 'Neto',
                  amount: netTotalCop.toCOP,
                  color: AppDesignColors.onSurface,
                ),
              ],
            ),
            const SizedBox(height: 24),

            PrimaryButton(
              label: 'Cerrar caja',
              icon: Icons.lock_outline,
              onPressed: onClosePressed,
              height: 48,
            ),
            const SizedBox(height: 12),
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
                    'Ver movimientos del turno',
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Sección Recordatorio de cierre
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
                        style: AppDesignTextStyles.regularInter12(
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
            const SizedBox(height: 24),
          ],
        ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required String amount,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppDesignColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppDesignColors.divider),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: AppDesignTextStyles.boldInter14(color),
            ),
          ],
        ),
      ),
    );
  }
}