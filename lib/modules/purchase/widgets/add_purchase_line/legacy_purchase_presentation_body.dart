import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/add_purchase_line/purchase_presentation_option_row.dart';

/// Presentaciones legacy (unidad / sixpack / caja) con el mismo diseño que configurable.
class LegacyPurchasePresentationBody extends StatelessWidget {
  const LegacyPurchasePresentationBody({
    super.key,
    required this.product,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final ProductModel product;
  final UnitType selectedType;
  final ValueChanged<UnitType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < UnitType.values.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final type = UnitType.values[i];
                final units = product.unitsPerPresentation(type);
                return PurchasePresentationOptionRow(
                  title: type.label,
                  factorHint: '×$units und',
                  selected: selectedType == type,
                  onTap: () => onTypeChanged(type),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
