import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart' show CurrencyExtension;
import 'package:punto_frio_donde_angel/data/data.dart'
    show UnitType, Temperature, ProductModel;
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

class PresentationBody extends StatelessWidget {
  const PresentationBody({
    super.key,
    required this.temperature,
    required this.product,
    required this.unit,
    required this.onUnitSelected,
  });
  final Temperature? temperature;
  final UnitType? unit;
  final Function(UnitType) onUnitSelected;
  final ProductModel product;

  bool get _isCold => temperature == Temperature.cold;

  int _price(UnitType u) => product.getPrice(u, _isCold);

  String _priceLine(UnitType u) {
    final p = _price(u);
    if (p <= 0) return 'Sin precio';
    if (u == UnitType.unit) return '${p.toCOP} c/u';
    return '${p.toCOP} total';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PresentationTileCard.square(
                  selected: unit == UnitType.unit,
                  cs: cs,
                  icon: Icons.sports_bar_rounded,
                  title: UnitType.unit.label,
                  priceLine: _priceLine(UnitType.unit),
                  onTap: () => onUnitSelected(UnitType.unit),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PresentationTileCard.square(
                  selected: unit == UnitType.sixpack,
                  cs: cs,
                  icon: Icons.grid_view_rounded,
                  title:
                      '${UnitType.sixpack.label} (x${UnitType.sixpack.multiplier})',
                  priceLine: _priceLine(UnitType.sixpack),
                  onTap: () => onUnitSelected(UnitType.sixpack),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PresentationTileCard.listRow(
            selected: unit == UnitType.box,
            cs: cs,
            icon: Icons.inventory_2_outlined,
            title:
                '${UnitType.box.label} (x${product.effectiveUnitsPerBox})',
            priceLine: _priceLine(UnitType.box),
            onTap: () => onUnitSelected(UnitType.box),
          ),
        ],
      ),
    );
  }
}
