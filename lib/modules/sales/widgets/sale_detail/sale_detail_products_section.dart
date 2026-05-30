import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Sección de productos (líneas de detalle) del detalle de venta.
class SaleDetailProductsSection extends StatelessWidget {
  const SaleDetailProductsSection({
    super.key,
    required this.details,
    required this.itemsCount,
  });

  final List<SaleDetailModel> details;
  final int itemsCount;

  @override
  Widget build(BuildContext context) {
    final count = details.isNotEmpty ? details.length : itemsCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'PRODUCTOS',
              style: AppDesignTextStyles.boldInter12(
                AppDesignColors.onSurfaceMuted,
              ).copyWith(letterSpacing: 0.8),
            ),
            const Spacer(),
            Text(
              '$count Items',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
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
                style: AppDesignTextStyles.regularInter13(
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

  final SaleDetailModel detail;

  @override
  Widget build(BuildContext context) {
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
              color: Colors.black.withValues(alpha: 0.04),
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
                      style: AppDesignTextStyles.boldInter14(
                        AppDesignColors.onSurface,
                      ).copyWith(height: 1.3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    detail.subtotal.toCOP,
                    style: AppDesignTextStyles.extraBoldInter14(
                      AppDesignColors.primary,
                    ),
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
          color: AppDesignColors.outlineVariant.withValues(alpha: 0.6),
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
