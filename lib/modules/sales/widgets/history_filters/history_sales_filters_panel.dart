import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_filters/history_sales_filter_section_label.dart';

/// Panel de filtros por periodo + bloque de categorías (solo diseño; estado vía parámetros).
///
/// Reutilizable en cualquier módulo: el padre conserva el borrador y aplica al confirmar.
class HistorySalesFiltersPanel extends StatelessWidget {
  const HistorySalesFiltersPanel({
    super.key,
    required this.periodRange,
    required this.onPeriodChanged,
    required this.categorySection,
    this.padding,
    this.periodSectionLabel = 'PERIODO',
    this.categorySectionLabel = 'CATEGORÍAS',
    this.initialPeriod,
  });

  final EdgeInsetsGeometry? padding;

  /// Rango del [PeriodSelector] (fin exclusivo, como en Firestore).
  final DateTimeRange periodRange;
  final ValueChanged<DateTimeRange> onPeriodChanged;

  /// Si null, se infiere con [inferPeriodFilterFromRange].
  final PeriodFilter? initialPeriod;

  final String periodSectionLabel;
  final String categorySectionLabel;

  /// Chips, listas u otro selector de categoría definido por el módulo padre.
  final Widget categorySection;

  @override
  Widget build(BuildContext context) {
    final period = initialPeriod ?? inferPeriodFilterFromRange(periodRange);

    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HistorySalesFilterSectionLabel(periodSectionLabel),
          const SizedBox(height: 8),
          PeriodSelector(
            key: ValueKey(
              '${periodRange.start.millisecondsSinceEpoch}-'
              '${periodRange.end.millisecondsSinceEpoch}',
            ),
            initialRange: periodRange,
            initialPeriod: period,
            onPeriodChanged: onPeriodChanged,
          ),
          const SizedBox(height: 20),
          HistorySalesFilterSectionLabel(categorySectionLabel),
          const SizedBox(height: 10),
          categorySection,
        ],
      ),
    );
  }
}
