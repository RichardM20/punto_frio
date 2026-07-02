import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Tarjeta hero con saldo pendiente y chip del deudor.
class DebtDetailHeroCard extends StatelessWidget {
  const DebtDetailHeroCard({super.key, required this.debt});

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final onHero = AppDesignColors.onPrimary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: AppDesignColors.primary,
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: IgnorePointer(
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onHero.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'PENDIENTE',
                    style: AppDesignTextStyles.semiboldInter11(
                      onHero.withValues(alpha: 0.82),
                    ).copyWith(letterSpacing: 1.1),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    debt.remainingAmountCop.toCOP,
                    style: AppDesignTextStyles.extraBoldManrope32(
                      onHero,
                    ).copyWith(height: 1.05),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: onHero.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.account_circle_outlined,
                            size: 20,
                            color: onHero,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              debt.debtorName,
                              style: AppDesignTextStyles.semiboldInter14(
                                onHero,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dos tarjetas tipo bento: total fiado e ítems, total abonos y cantidad de pagos.
class DebtDetailQuickStatsRow extends StatelessWidget {
  const DebtDetailQuickStatsRow({
    super.key,
    required this.debt,
    required this.lineCount,
    required this.paymentCount,
  });

  final DebtModel debt;
  final int lineCount;
  final int paymentCount;

  @override
  Widget build(BuildContext context) {
    // En un scroll vertical el eje cruzado del [Row] es vertical y queda sin
    // tope: [CrossAxisAlignment.stretch] exige altura finita y rompe el layout.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _BentoStatCard(
            icon: Icons.shopping_bag_outlined,
            iconBackground: AppDesignColors.primarySurface,
            iconColor: AppDesignColors.primaryDark,
            badgeLabel: '$lineCount ${lineCount == 1 ? 'ítem' : 'ítems'}',
            badgeColor: AppDesignColors.primary,
            caption: 'Total por cobrar',
            amount: debt.totalAmountCop.toCOP,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _BentoStatCard(
            icon: Icons.payments_outlined,
            iconBackground: AppDesignColors.errorSurface,
            iconColor: AppDesignColors.error,
            badgeLabel: '$paymentCount ${paymentCount == 1 ? 'pago' : 'pagos'}',
            badgeColor: AppDesignColors.error,
            caption: 'Total abonos',
            amount: debt.paidAmountCop.toCOP,
          ),
        ),
      ],
    );
  }
}

class _BentoStatCard extends StatelessWidget {
  const _BentoStatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.badgeLabel,
    required this.badgeColor,
    required this.caption,
    required this.amount,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String badgeLabel;
  final Color badgeColor;
  final String caption;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppDesignColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(icon, size: 22, color: iconColor),
                  ),
                ),
                const Spacer(),
                Text(
                  badgeLabel,
                  style: AppDesignTextStyles.semiboldInter14(badgeColor),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              caption,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: AppDesignTextStyles.semiboldInter18(
                AppDesignColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
