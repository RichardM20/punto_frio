import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Fila de conteo de unidades base por producto.
class InventoryPeriodProductCountRow extends StatelessWidget {
  const InventoryPeriodProductCountRow({
    super.key,
    required this.productName,
    required this.controller,
    required this.enabled,
    this.stockUnits,
    this.showStockColumn = false,
    this.useTableLayout = false,
    this.zebra = false,
    this.onChanged,
  });

  final String productName;
  final TextEditingController controller;
  final bool enabled;
  final int? stockUnits;
  final bool showStockColumn;
  final bool useTableLayout;
  final bool zebra;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    if (useTableLayout) {
      return _TableRow(
        productName: productName,
        controller: controller,
        enabled: enabled,
        stockUnits: stockUnits,
        showStockColumn: showStockColumn,
        zebra: zebra,
        onChanged: onChanged,
      );
    }

    return _CardRow(
      productName: productName,
      controller: controller,
      enabled: enabled,
      stockUnits: stockUnits,
      onChanged: onChanged,
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.productName,
    required this.controller,
    required this.enabled,
    this.stockUnits,
    this.onChanged,
  });

  final String productName;
  final TextEditingController controller;
  final bool enabled;
  final int? stockUnits;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: AppDesignTextStyles.semiboldInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                if (stockUnits != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Stock sistema: $stockUnits u.',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          IgnorePointer(
            ignoring: !enabled,
            child: CompactNumericField(
              controller: controller,
              width: 88,
              suffixText: 'u.',
              onChanged: (_) => onChanged?.call(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.productName,
    required this.controller,
    required this.enabled,
    this.stockUnits,
    this.showStockColumn = false,
    this.zebra = false,
    this.onChanged,
  });

  final String productName;
  final TextEditingController controller;
  final bool enabled;
  final int? stockUnits;
  final bool showStockColumn;
  final bool zebra;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: zebra
            ? AppDesignColors.surfaceContainerLow
            : AppDesignColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppDesignColors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            flex: showStockColumn ? 5 : 7,
            child: Text(
              productName,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (showStockColumn)
            Expanded(
              flex: 2,
              child: Text(
                stockUnits != null ? '$stockUnits u.' : '—',
                textAlign: TextAlign.center,
                style: AppDesignTextStyles.regularInter13(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: IgnorePointer(
                ignoring: !enabled,
                child: CompactNumericField(
                  controller: controller,
                  width: 96,
                  suffixText: 'u.',
                  onChanged: (_) => onChanged?.call(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
