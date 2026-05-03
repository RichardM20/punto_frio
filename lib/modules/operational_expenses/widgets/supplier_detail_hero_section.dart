import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Cabecera tipo «hero» y totales del periodo en detalle de proveedor.
///
/// Muestra saldo pendiente global y totales filtrados por periodo (BR-G14).
class SupplierDetailHeroSection extends StatelessWidget {
  const SupplierDetailHeroSection({
    super.key,
    required this.supplier,
    required this.debtPeriodTotalCop,
    required this.paymentPeriodTotalCop,
  });

  final SupplierModel supplier;
  final int debtPeriodTotalCop;
  final int paymentPeriodTotalCop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final onHero = cs.onPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ColoredBox(
            color: cs.primary,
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
                    children: [
                      Text(
                        'SALDO PENDIENTE',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: onHero.withValues(alpha: 0.82),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        supplier.outstandingBalanceCop.toCOP,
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
                                Icons.storefront_outlined,
                                size: 20,
                                color: onHero,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  supplier.name,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: onHero,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 2,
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
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _PeriodStatTile(
                label: 'Nuevas deudas (periodo)',
                amountCop: debtPeriodTotalCop,
                color: cs.errorContainer,
                onColor: cs.onErrorContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PeriodStatTile(
                label: 'Abonos (periodo)',
                amountCop: paymentPeriodTotalCop,
                color: cs.secondaryContainer,
                onColor: cs.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PeriodStatTile extends StatelessWidget {
  const _PeriodStatTile({
    required this.label,
    required this.amountCop,
    required this.color,
    required this.onColor,
  });

  final String label;
  final int amountCop;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: onColor.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              amountCop.toCOP,
              style: theme.textTheme.titleMedium?.copyWith(
                color: onColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
