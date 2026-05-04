import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Cabecera tipo «hero» y total de pagos del periodo en detalle de proveedor.
class SupplierDetailHeroSection extends StatelessWidget {
  const SupplierDetailHeroSection({
    super.key,
    required this.supplier,
    required this.paymentPeriodTotalCop,
  });

  final SupplierModel supplier;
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
                    spacing: 6,
                    children: [
                      Text(
                        supplier.name,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          fontSize: 28,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      if (supplier.phone.isNotEmpty)
                        ChipDetailContact(
                          onHero: onHero,
                          label: supplier.phone.isNotEmpty
                              ? supplier.phone
                              : 'Sin contacto',
                        ),
                      if (supplier.email.isNotEmpty)
                        ChipDetailContact(
                          onHero: onHero,
                          label: supplier.email.isNotEmpty
                              ? supplier.email
                              : 'Sin contacto',
                        ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  top: 10,
                  right: 0,
                  child: _PeriodStatTile(
                    label: 'Pagos',
                    amountCop: paymentPeriodTotalCop,
                    color: cs.secondaryContainer,
                    onColor: cs.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ChipDetailContact extends StatelessWidget {
  const ChipDetailContact({
    super.key,
    required this.onHero,
    required this.label,
  });

  final Color onHero;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: BoxConstraints(maxWidth: 190),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.storefront_outlined, size: 20, color: onHero),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: onHero,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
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
    return Container(
      width: 140,
      constraints: BoxConstraints(maxWidth: 150),
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 6,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amountCop.toCOP,
              maxLines: 1,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
