import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Lista de [sale_presentations] con precio según temperatura/modo (venta configurable).
class ConfigurablePresentationBody extends StatelessWidget {
  const ConfigurablePresentationBody({
    super.key,
    required this.product,
    required this.temperature,
    required this.selectedPresentationId,
    required this.onPresentationSelected,
  });

  final ProductModel product;
  final Temperature temperature;
  final String? selectedPresentationId;
  final void Function(SalePresentationPick pick) onPresentationSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final picks = salePresentationPicks(
      product: product,
      temperature: temperature,
    );

    if (picks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Este producto no tiene presentaciones con precio de venta. '
          'Configúralo en Inventario.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurface.withValues(alpha: 0.7),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < picks.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _PresentationRow(
              pick: picks[i],
              selected: selectedPresentationId == picks[i].id,
              cs: cs,
              suffix: product.baseUnitType,
              onTap: () => onPresentationSelected(picks[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _PresentationRow extends StatelessWidget {
  const _PresentationRow({
    required this.pick,
    required this.selected,
    required this.cs,
    required this.suffix,
    required this.onTap,
  });

  final SalePresentationPick pick;
  final bool selected;
  final ColorScheme cs;
  final String suffix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final convSuffix = conversionSuffixForBaseUnit(suffix);
    final priceLine = pick.priceCop <= 0
        ? 'Sin precio'
        : '${pick.priceCop.toCOP} total';

    return PresentationTileCard.listRow(
      selected: selected,
      cs: cs,
      icon: Icons.layers_outlined,
      title: '${pick.name} (×${pick.conversionFactor} $convSuffix)',
      priceLine: priceLine,
      onTap: onTap,
    );
  }
}
