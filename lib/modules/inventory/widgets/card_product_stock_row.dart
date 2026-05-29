import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Fila de chips con stock actual por presentación de venta.
class CardProductStockRow extends StatelessWidget {
  const CardProductStockRow({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final chips = _stockChips();
    if (chips.isEmpty) return const SizedBox.shrink();

    if (chips.length <= 3) {
      return Row(
        spacing: 6,
        children: [
          for (final chip in chips)
            Expanded(
              child: _StockChip(label: chip.label, suffix: chip.suffix),
            ),
        ],
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final chip in chips)
          _StockChip(label: chip.label, suffix: chip.suffix),
      ],
    );
  }

  List<({String label, String suffix})> _stockChips() {
    final presentations = product.salePresentations;
    if (presentations.isNotEmpty) {
      final quantities = distributedPresentationQuantities(
        presentations: presentations,
        totalStockUnits: product.stockUnits,
      );
      final chips = <({String label, String suffix})>[];
      for (var i = 0; i < presentations.length; i++) {
        final qty = quantities[i];
        final p = presentations[i];
        chips.add((
          label: p.name,
          suffix: '$qty ${presentationQuantitySuffix(p.name)}',
        ));
      }
      return chips;
    }

    return [
      if (product.stockBoxes > 0)
        (label: UnitType.box.label, suffix: '${product.stockBoxes} caj'),
      if (product.stockSixpacks > 0)
        (label: UnitType.sixpack.label, suffix: '${product.stockSixpacks} six'),
      if (product.stockLooseUnits > 0)
        (label: UnitType.unit.label, suffix: '${product.stockLooseUnits} und'),
    ];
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
                style: AppDesignTextStyles.boldInter14(),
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
                  style: AppDesignTextStyles.regularInter12(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
