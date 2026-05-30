import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Sección de productos surtidos del detalle de compra.
class PurchaseDetailProductsSection extends StatelessWidget {
  const PurchaseDetailProductsSection({
    super.key,
    required this.details,
    required this.itemsCount,
  });

  final List<PurchaseDetailModel> details;
  final int itemsCount;

  static TextStyle _sectionLabelStyle() {
    return AppDesignTextStyles.semiboldInter12(
      AppDesignColors.onSurfaceMuted,
    ).copyWith(letterSpacing: 0.8);
  }

  @override
  Widget build(BuildContext context) {
    final count = details.isNotEmpty ? details.length : itemsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('PRODUCTOS SURTIDOS', style: _sectionLabelStyle()),
            const Spacer(),
            Text(
              '$count Items',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ).copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (details.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Sin líneas de detalle',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...details.map((d) => _ProductDetailCard(detail: d)),
      ],
    );
  }
}

class _ProductDetailCard extends StatelessWidget {
  const _ProductDetailCard({required this.detail});

  final PurchaseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final accent = AppDesignColors.primary;
    final segments = detail.historyDetailMetaLine
        .split(' · ')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppDesignColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppDesignColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 1),
              blurRadius: 4,
              color: AppDesignColors.onSurface.withValues(alpha: 0.04),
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
                  Expanded(
                    child: Text(
                      detail.productName,
                      style: AppDesignTextStyles.semiboldInter14().copyWith(
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    detail.totalCost.toCOP,
                    style: AppDesignTextStyles.extraBoldInter14(accent),
                  ),
                ],
              ),
              if (segments.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: segments.map(_MetaChip.new).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppDesignColors.divider.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: AppDesignTextStyles.regularInter11(
            AppDesignColors.onSurfaceMuted,
          ).copyWith(height: 1.25),
        ),
      ),
    );
  }
}
