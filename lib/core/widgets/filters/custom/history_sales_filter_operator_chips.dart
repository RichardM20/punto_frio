import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Chips de filtro por operador (dueño + ayudantes).
class HistorySalesFilterOperatorChips extends StatelessWidget {
  const HistorySalesFilterOperatorChips({
    super.key,
    required this.options,
    required this.selectedOperatorId,
    required this.onSelected,
  });

  final List<SalesHistoryOperatorOption> options;
  final String selectedOperatorId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final opt in options)
          SalesHistoryCategoryChip(
            label: opt.label,
            selected: selectedOperatorId == opt.id,
            onTap: () => onSelected(opt.id),
          ),
      ],
    );
  }
}
