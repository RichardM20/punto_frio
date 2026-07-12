import 'package:flutter/material.dart';

/// Medidas compartidas de columnas en la tabla de conteo por producto.
abstract final class InventoryPeriodProductCountTableLayout {
  static const double stockColumnWidth = 104;
  static const double unitsColumnWidth = 120;
  static const double columnGap = 12;

  static const int _productFlex = 4;
  static const int _stockFlex = 3;
  static const int _unitsFlex = 4;
}

/// Fila de encabezado o datos con el mismo reparto de columnas (mobile flex / web fijo).
class InventoryPeriodProductCountTableRowLayout extends StatelessWidget {
  const InventoryPeriodProductCountTableRowLayout({
    super.key,
    required this.compact,
    required this.showStockColumn,
    required this.product,
    this.stock,
    required this.units,
  });

  final bool compact;
  final bool showStockColumn;
  final Widget product;
  final Widget? stock;
  final Widget units;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: showStockColumn
                ? InventoryPeriodProductCountTableLayout._productFlex
                : InventoryPeriodProductCountTableLayout._productFlex + 1,
            child: product,
          ),
          if (showStockColumn) ...[
            const SizedBox(width: 8),
            Expanded(
              flex: InventoryPeriodProductCountTableLayout._stockFlex,
              child: stock ?? const SizedBox.shrink(),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            flex: InventoryPeriodProductCountTableLayout._unitsFlex,
            child: units,
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: product),
        if (showStockColumn) ...[
          const SizedBox(width: InventoryPeriodProductCountTableLayout.columnGap),
          SizedBox(
            width: InventoryPeriodProductCountTableLayout.stockColumnWidth,
            child: stock ?? const SizedBox.shrink(),
          ),
        ],
        const SizedBox(width: InventoryPeriodProductCountTableLayout.columnGap),
        SizedBox(
          width: InventoryPeriodProductCountTableLayout.unitsColumnWidth,
          child: units,
        ),
      ],
    );
  }
}
