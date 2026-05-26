import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Abre el sheet custom de filtros del historial de ventas.
void showCustomFiltersSheet({
  required Future<void> Function({DateTimeRange<DateTime>? range})
  onSelectedPeriodRange,
  required Future<void> Function(String categoryId) onSelectedCategoryId,
  required DateTimeRange<DateTime> initialRange,
  required String initialCategoryId,
}) {
  Get.bottomSheet<void>(
    CustomFiltersSheet(
      initialRange: initialRange,
      initialCategoryId: initialCategoryId,
      onSelectedPeriodRange: onSelectedPeriodRange,
      onSelectedCategoryId: onSelectedCategoryId,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Bottom sheet de filtros del historial (estado local + [HistoryController] al aplicar).
class CustomFiltersSheet extends StatefulWidget {
  const CustomFiltersSheet({
    super.key,
    required this.onSelectedPeriodRange,
    required this.onSelectedCategoryId,
    required this.initialRange,
    required this.initialCategoryId,
  });

  final Future<void> Function({DateTimeRange<DateTime>? range})
  onSelectedPeriodRange;
  final Future<void> Function(String categoryId) onSelectedCategoryId;
  final DateTimeRange<DateTime> initialRange;
  final String initialCategoryId;

  @override
  State<CustomFiltersSheet> createState() => _CustomFiltersSheetState();
}

class _CustomFiltersSheetState extends State<CustomFiltersSheet> {
  late DateTimeRange _pendingRange;
  late String _pendingCategoryId;
  bool _categoriesExpanded = false;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _pendingRange = widget.initialRange;
    _pendingCategoryId = widget.initialCategoryId;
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
      final rangeChanged = !_sameRange(_pendingRange, widget.initialRange);
      final categoryChanged = _pendingCategoryId != widget.initialCategoryId;

      if (rangeChanged) {
        await widget.onSelectedPeriodRange(range: _pendingRange);
      }
      if (categoryChanged) {
        await widget.onSelectedCategoryId(_pendingCategoryId);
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
      title: 'Filtros',
      backgroundColor: AppDesignColors.surface,
      titleTrailing: IconButton(
        tooltip: 'Cerrar',
        onPressed: () => Get.back<void>(),
        icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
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
        color: AppDesignColors.primary,
        isLoading: _applying,
        onPressed: _applying ? null : _applyFilters,
      ),
    );
  }
}
