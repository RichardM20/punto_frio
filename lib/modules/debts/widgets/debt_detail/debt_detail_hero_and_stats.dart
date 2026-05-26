import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Tarjeta hero con saldo pendiente y chip del deudor.
class DebtDetailHeroCard extends StatelessWidget {
  const DebtDetailHeroCard({super.key, required this.debt});

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'PENDIENTE',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: onHero.withValues(alpha: 0.82),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    debt.remainingAmountCop.toCOP,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: onHero,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                      fontSize: 36,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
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
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: onHero,
                                fontWeight: FontWeight.w700,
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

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
            caption: 'Total fiado',
            amount: debt.totalAmountCop.toCOP,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _BentoStatCard(
            icon: Icons.payments_outlined,
            iconBackground: cs.errorContainer,
            iconColor: cs.onErrorContainer,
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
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
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppDesignColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
