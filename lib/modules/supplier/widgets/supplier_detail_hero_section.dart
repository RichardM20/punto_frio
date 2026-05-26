import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Cabecera tipo «hero»: deuda total reconocida y pagos del periodo filtrado.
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
    const onHero = AppDesignColors.onPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ClipRRect(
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
