import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_row.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_table_layout.dart';

/// Encabezado de columnas de la tabla de conteo.
class InventoryPeriodProductCountTableHeader extends StatelessWidget {
  const InventoryPeriodProductCountTableHeader({
    super.key,
    this.showStockColumn = true,
    this.compact = false,
  });

  final bool showStockColumn;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 16,
        vertical: compact ? 8 : 8,
      ),
      child: InventoryPeriodProductCountTableRowLayout(
        compact: compact,
        showStockColumn: showStockColumn,
        product: Text(
          'PRODUCTO',
          style: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSurfaceMuted,
          ),
        ),
        stock: Text(
          'Inventario actual',
          textAlign: TextAlign.center,
          style: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSurfaceMuted,
          ),
        ),
        units: Text(
          'Inventario físico',
          textAlign: TextAlign.right,
          style: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSurfaceMuted,
          ),
        ),
      ),
    );
  }
}

/// Cuerpo del formulario de conteo por producto (pantalla dedicada).
class InventoryPeriodProductCountFormBody extends StatelessWidget {
  const InventoryPeriodProductCountFormBody({
    super.key,
    required this.subtitle,
    this.isModal = false,
    this.compact = true,
    required this.filteredProducts,
    required this.controllers,
    required this.searchController,
    required this.discountController,
    required this.showCopyFromStock,
    this.showDiscountField = true,
    required this.isSubmitting,
    required this.filledCount,
    required this.totalCount,
    required this.onSearchChanged,
    required this.onCopyFromStock,
    required this.onCountChanged,
    this.compactToolbar = true,
  });

  final String subtitle;
  final bool isModal;
  final bool compact;
  final List<ProductModel> filteredProducts;
  final Map<String, TextEditingController> controllers;
  final TextEditingController searchController;
  final TextEditingController discountController;
  final bool showCopyFromStock;
  final bool showDiscountField;
  final bool isSubmitting;
  final int filledCount;
  final int totalCount;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCopyFromStock;
  final VoidCallback onCountChanged;
  final bool compactToolbar;

  @override
  Widget build(BuildContext context) {
    final table = _ProductCountTable(
      compact: compact,
      showCopyFromStock: showCopyFromStock,
      isSubmitting: isSubmitting,
      filteredProducts: filteredProducts,
      controllers: controllers,
      onCountChanged: onCountChanged,
    );

    if (compactToolbar) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (!isModal) ...[
            Text(
              subtitle,
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ],
          _SearchToolbar(
            searchController: searchController,
            onSearchChanged: onSearchChanged,
            showCopyFromStock: showCopyFromStock,
            isSubmitting: isSubmitting,
            onCopyFromStock: onCopyFromStock,
            compact: true,
          ),
          InventoryPeriodCountSummaryChip(
            filled: filledCount,
            total: totalCount,
          ),
          Flexible(child: table),
          if (showDiscountField) ...[
            PriceInputField(
              labelText: 'Descuento del periodo (COP)',
              controller: discountController,
              showCurrencyPrefix: false,
            ),
          ],
        ],
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: LayoutService.inventoryPeriodCountTableMaxWidth,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(
              subtitle,
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            _SearchToolbar(
              searchController: searchController,
              onSearchChanged: onSearchChanged,
              showCopyFromStock: showCopyFromStock,
              isSubmitting: isSubmitting,
              onCopyFromStock: onCopyFromStock,
              compact: false,
            ),
            Flexible(child: table),
          ],
        ),
      ),
    );
  }
}

class _ProductCountTable extends StatelessWidget {
  const _ProductCountTable({
    required this.compact,
    required this.showCopyFromStock,
    required this.isSubmitting,
    required this.filteredProducts,
    required this.controllers,
    required this.onCountChanged,
  });

  final bool compact;
  final bool showCopyFromStock;
  final bool isSubmitting;
  final List<ProductModel> filteredProducts;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onCountChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(compact ? 12 : 10),
        border: Border.all(color: AppDesignColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InventoryPeriodProductCountTableHeader(
            showStockColumn: showCopyFromStock,
            compact: compact,
          ),
          Divider(height: 1, color: AppDesignColors.dividerAlpha35),
          Flexible(
            child: filteredProducts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No hay productos que coincidan con la búsqueda.',
                        textAlign: TextAlign.center,
                        style: AppDesignTextStyles.regularInter13(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: filteredProducts.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      color: AppDesignColors.dividerAlpha35,
                    ),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final ctrl = controllers[product.id]!;
                      return InventoryPeriodProductCountRow(
                        productName: product.name,
                        controller: ctrl,
                        enabled: !isSubmitting,
                        stockUnits: showCopyFromStock
                            ? product.stockUnits
                            : null,
                        showStockColumn: showCopyFromStock,
                        compact: compact,
                        zebra: index.isOdd,
                        onChanged: onCountChanged,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class InventoryPeriodCountSummaryChip extends StatelessWidget {
  const InventoryPeriodCountSummaryChip({
    super.key,
    required this.filled,
    required this.total,
    this.stretch = true,
  });

  final int filled;
  final int total;
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppDesignColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: AppDesignColors.primary,
          ),
          const SizedBox(width: 8),
          if (stretch)
            Expanded(
              child: Text(
                '$filled de $total productos con conteo físico',
                style: AppDesignTextStyles.semiboldInter13(
                  AppDesignColors.primaryDark,
                ),
              ),
            )
          else
            Text(
              '$filled de $total productos con conteo físico',
              style: AppDesignTextStyles.semiboldInter13(
                AppDesignColors.primaryDark,
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchToolbar extends StatelessWidget {
  const _SearchToolbar({
    required this.searchController,
    required this.onSearchChanged,
    required this.showCopyFromStock,
    required this.isSubmitting,
    required this.onCopyFromStock,
    this.compact = true,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool showCopyFromStock;
  final bool isSubmitting;
  final VoidCallback onCopyFromStock;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 12,
      children: [
        Expanded(
          child: CustomTextField(
            labelText: 'Buscar producto',
            controller: searchController,
            onChanged: onSearchChanged,
          ),
        ),
        if (showCopyFromStock)
          compact
              ? Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppDesignColors.primaryExtraLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppDesignColors.primary.withValues(alpha: 0.15),
                    ),
                  ),
                  child: IconButton(
                    tooltip: 'Igualar al stock del sistema',
                    icon: const Icon(Icons.content_copy_outlined),
                    onPressed: isSubmitting ? null : onCopyFromStock,
                  ),
                )
              : OutlinedPrimaryButton(
                  height: 48,
                  fullWidth: false,
                  label: 'Igualar al sistema',
                  icon: Icons.content_copy_outlined,
                  onPressed: isSubmitting ? null : onCopyFromStock,
                ),
      ],
    );
  }
}
