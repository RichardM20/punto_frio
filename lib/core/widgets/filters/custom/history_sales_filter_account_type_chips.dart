import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Chips de filtro por tipo de cuenta (efectivo / banco / mixto).
class HistorySalesFilterAccountTypeChips extends StatelessWidget {
  const HistorySalesFilterAccountTypeChips({
    super.key,
    required this.selectedAccountTypeId,
    required this.onSelected,
  });

  final String selectedAccountTypeId;
  final ValueChanged<String> onSelected;

  static const _options = [
    kSalesHistoryAccountTypeAll,
    kSalesHistoryAccountTypeCash,
    kSalesHistoryAccountTypeBank,
    kSalesHistoryAccountTypeMixed,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final id in _options)
          SalesHistoryCategoryChip(
            label: salesHistoryAccountTypeLabel(id),
            selected: selectedAccountTypeId == id,
            onTap: () => onSelected(id),
          ),
      ],
    );
  }
}
