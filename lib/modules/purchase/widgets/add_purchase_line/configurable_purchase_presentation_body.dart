import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/add_purchase_line/purchase_presentation_option_row.dart';

/// Lista de [sale_presentations] para surtir (compra configurable).
class ConfigurablePurchasePresentationBody extends StatelessWidget {
  const ConfigurablePurchasePresentationBody({
    super.key,
    required this.product,
    required this.selectedPresentationId,
    required this.onPresentationSelected,
  });

  final ProductModel product;
  final String? selectedPresentationId;
  final void Function(SalePresentationPick pick) onPresentationSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final picks = purchasePresentationPicks(product);
    final suffix = conversionSuffixForBaseUnit(product.baseUnitType);

    if (picks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Este producto no tiene presentaciones de compra. '
          'Configúralo en Inventario.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: cs.onSurface.withValues(alpha: 0.7),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < picks.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            PurchasePresentationOptionRow(
              title: picks[i].name,
              factorHint: '×${picks[i].conversionFactor} $suffix',
              selected: selectedPresentationId == picks[i].id,
              onTap: () => onPresentationSelected(picks[i]),
            ),
          ],
        ],
      ),
    );
  }
}
