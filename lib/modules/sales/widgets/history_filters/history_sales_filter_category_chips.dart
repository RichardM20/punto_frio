import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_filters/sales_history_category_chip.dart';

/// Chips de categoría del sheet de filtros (preview + Ver más / Ver menos).
class HistorySalesFilterCategoryChips extends StatelessWidget {
  const HistorySalesFilterCategoryChips({
    super.key,
    required this.selectedCategoryId,
    required this.expanded,
    required this.onSelected,
    required this.onToggleExpanded,
  });

  final String selectedCategoryId;
  final bool expanded;
  final ValueChanged<String> onSelected;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final preview = salesHistoryFilterSheetCategoryPreview();
    final overflow = salesHistoryFilterSheetCategoryOverflow();
    final hasOverflow = overflow.isNotEmpty;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SalesHistoryCategoryChip(
          label: 'Todas',
          selected: selectedCategoryId == kSalesHistoryCategoryAll,
          onTap: () => onSelected(kSalesHistoryCategoryAll),
        ),
        for (final cat in preview)
          SalesHistoryCategoryChip(
            label: cat.label,
            selected: selectedCategoryId == cat.id,
            onTap: () => onSelected(cat.id),
          ),
        if (hasOverflow && !expanded)
          LinkTextButton(
            label: 'Ver más',
            dense: true,
            onPressed: onToggleExpanded,
          ),
        if (expanded) ...[
          for (final cat in overflow)
            SalesHistoryCategoryChip(
              label: cat.label,
              selected: selectedCategoryId == cat.id,
              onTap: () => onSelected(cat.id),
            ),
          LinkTextButton(
            label: 'Ver menos',
            dense: true,
            onPressed: onToggleExpanded,
          ),
        ],
      ],
    );
  }
}
