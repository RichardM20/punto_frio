import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_filters/history_sales_filter_category_chips.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_filters/history_sales_filters_panel.dart';

/// Abre el sheet custom de filtros del historial de ventas.
void showCustomHistorySalesFiltersSheet() {
  Get.bottomSheet<void>(
    const CustomHistorySalesFiltersSheet(),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Bottom sheet de filtros del historial (estado local + [HistoryController] al aplicar).
class CustomHistorySalesFiltersSheet extends StatefulWidget {
  const CustomHistorySalesFiltersSheet({super.key});

  @override
  State<CustomHistorySalesFiltersSheet> createState() =>
      _CustomHistorySalesFiltersSheetState();
}

class _CustomHistorySalesFiltersSheetState
    extends State<CustomHistorySalesFiltersSheet> {
  late DateTimeRange _pendingRange;
  late String _pendingCategoryId;
  bool _categoriesExpanded = false;
  bool _applying = false;

  HistoryController get _history => HistoryController.to;

  @override
  void initState() {
    super.initState();
    _pendingRange = _history.selectedRange.value;
    _pendingCategoryId = _history.selectedCategoryId.value;
    _categoriesExpanded = salesHistoryCategoryRequiresExpandedPreview(
      _pendingCategoryId,
    );
  }

  bool _sameRange(DateTimeRange a, DateTimeRange b) {
    return a.start.year == b.start.year &&
        a.start.month == b.start.month &&
        a.start.day == b.start.day &&
        a.end.year == b.end.year &&
        a.end.month == b.end.month &&
        a.end.day == b.end.day;
  }

  Future<void> _applyFilters() async {
    if (_applying) return;
    setState(() => _applying = true);
    try {
      final rangeChanged =
          !_sameRange(_pendingRange, _history.selectedRange.value);
      final categoryChanged =
          _pendingCategoryId != _history.selectedCategoryId.value;

      if (rangeChanged) {
        await _history.loadSalesForRange(range: _pendingRange);
      }
      if (categoryChanged) {
        await _history.setCategoryFilter(_pendingCategoryId);
      }
      if (mounted) Get.back<void>();
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxH = MediaQuery.sizeOf(context).height * 0.8;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Filtros de reporte',
      backgroundColor: AppDesignTokens.surface,
      titleTrailing: IconButton(
        tooltip: 'Cerrar',
        onPressed: () => Get.back<void>(),
        icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
      ),
      body: SingleChildScrollView(
        child: HistorySalesFiltersPanel(
          padding: EdgeInsets.zero,
          periodRange: _pendingRange,
          onPeriodChanged: (range) => setState(() => _pendingRange = range),
          categorySection: HistorySalesFilterCategoryChips(
            selectedCategoryId: _pendingCategoryId,
            expanded: _categoriesExpanded,
            onSelected: (id) => setState(() => _pendingCategoryId = id),
            onToggleExpanded: () =>
                setState(() => _categoriesExpanded = !_categoriesExpanded),
          ),
        ),
      ),
      footer: PrimaryButton(
        label: 'Aplicar filtros',
        icon: Icons.check,
        color: AppDesignTokens.primary,
        isLoading: _applying,
        onPressed: _applying ? null : _applyFilters,
      ),
    );
  }
}
