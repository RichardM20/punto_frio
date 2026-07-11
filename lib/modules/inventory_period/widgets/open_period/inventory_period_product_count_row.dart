import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_table_layout.dart';

/// Fila de tabla para conteo de unidades base por producto.
class InventoryPeriodProductCountRow extends StatelessWidget {
  const InventoryPeriodProductCountRow({
    super.key,
    required this.productName,
    required this.controller,
    required this.enabled,
    this.stockUnits,
    this.showStockColumn = false,
    this.compact = true,
    this.zebra = false,
    this.onChanged,
  });

  final String productName;
  final TextEditingController controller;
  final bool enabled;
  final int? stockUnits;
  final bool showStockColumn;
  final bool compact;
  final bool zebra;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 16,
        vertical: compact ? 8 : 8,
      ),
      color: zebra ? AppDesignColors.surfaceContainerLow : AppDesignColors.surface,
      child: InventoryPeriodProductCountTableRowLayout(
        compact: compact,
        showStockColumn: showStockColumn,
        product: Text(
          productName,
          style: AppDesignTextStyles.semiboldInter14(
            AppDesignColors.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        stock: Text(
          stockUnits != null ? '$stockUnits u.' : '—',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppDesignTextStyles.semiboldInter13(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        units: Align(
          alignment: Alignment.centerRight,
          child: IgnorePointer(
            ignoring: !enabled,
            child: CompactNumericField(
              controller: controller,
              expandWidth: compact,
              width: compact ? 80 : 112,
              height: compact ? 44 : 40,
              suffixText: 'u.',
              onChanged: (_) => onChanged?.call(),
            ),
          ),
        ),
      ),
    );
  }
}
