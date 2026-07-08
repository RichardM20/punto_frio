import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Cantidad y costo total en el sheet de surtido/compra (proporciones mobile vs web).
class PurchaseLineQuantityCostRow extends StatelessWidget {
  const PurchaseLineQuantityCostRow({
    super.key,
    required this.quantityStepper,
    required this.costField,
  });

  final Widget quantityStepper;
  final Widget costField;

  static const double _wideQtyWidth = 196;
  static const double _wideCostMaxWidth = 280;

  @override
  Widget build(BuildContext context) {
    final usesWide = PlatformLayout.usesWideLayoutForContext(context);

    if (!usesWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(child: quantityStepper),
          Expanded(child: costField),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SizedBox(width: _wideQtyWidth, child: quantityStepper),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _wideCostMaxWidth),
            child: costField,
          ),
        ),
      ],
    );
  }
}
