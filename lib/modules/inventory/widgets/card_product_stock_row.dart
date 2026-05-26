import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila de chips con las presentaciones de venta y su factor de conversión.
class CardProductStockRow extends StatelessWidget {
  const CardProductStockRow({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final presentations = product.salePresentations;
    if (presentations.length <= 3) {
      return Row(
        spacing: 6,
        children: presentations.map((p) {
          final suffix = conversionSuffixForBaseUnit(product.baseUnitType);
          return Expanded(
            child: _StockChip(
              label: p.name,
              suffix: '${p.conversionFactor} $suffix',
            ),
          );
        }).toList(),
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: presentations.map((p) {
        final suffix = conversionSuffixForBaseUnit(product.baseUnitType);
        return _StockChip(
          label: p.name,
          suffix: '${p.conversionFactor} $suffix',
        );
      }).toList(),
    );
  }
}

class _StockChip extends StatelessWidget {
  const _StockChip({required this.label, this.suffix});

  final String label;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppDesignColors.onSurface,
                ),
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  suffix!,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
