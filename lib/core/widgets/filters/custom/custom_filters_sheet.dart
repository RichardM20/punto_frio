import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Abre el sheet custom de filtros del historial de ventas.
void showCustomFiltersSheet({
  required Future<void> Function({DateTimeRange<DateTime>? range})
  onSelectedPeriodRange,
  required Future<void> Function(String categoryId) onSelectedCategoryId,
  required Future<void> Function(String accountTypeId) onSelectedAccountTypeId,
  required Future<void> Function(String operatorId) onSelectedOperatorId,
  required DateTimeRange<DateTime> initialRange,
  required String initialCategoryId,
  required String initialAccountTypeId,
  required String initialOperatorId,
  required List<SalesHistoryOperatorOption> operatorOptions,
  required bool showOperatorFilter,
}) {
  Get.bottomSheet<void>(
    CustomFiltersSheet(
      initialRange: initialRange,
      initialCategoryId: initialCategoryId,
      initialAccountTypeId: initialAccountTypeId,
      initialOperatorId: initialOperatorId,
      operatorOptions: operatorOptions,
      showOperatorFilter: showOperatorFilter,
      onSelectedPeriodRange: onSelectedPeriodRange,
      onSelectedCategoryId: onSelectedCategoryId,
      onSelectedAccountTypeId: onSelectedAccountTypeId,
      onSelectedOperatorId: onSelectedOperatorId,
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
    required this.onSelectedAccountTypeId,
    required this.onSelectedOperatorId,
    required this.initialRange,
    required this.initialCategoryId,
    required this.initialAccountTypeId,
    required this.initialOperatorId,
    required this.operatorOptions,
    required this.showOperatorFilter,
  });

  final Future<void> Function({DateTimeRange<DateTime>? range})
  onSelectedPeriodRange;
  final Future<void> Function(String categoryId) onSelectedCategoryId;
  final Future<void> Function(String accountTypeId) onSelectedAccountTypeId;
  final Future<void> Function(String operatorId) onSelectedOperatorId;
  final DateTimeRange<DateTime> initialRange;
  final String initialCategoryId;
  final String initialAccountTypeId;
  final String initialOperatorId;
  final List<SalesHistoryOperatorOption> operatorOptions;
  final bool showOperatorFilter;

  @override
  State<CustomFiltersSheet> createState() => _CustomFiltersSheetState();
}

class _CustomFiltersSheetState extends State<CustomFiltersSheet> {
  late DateTimeRange _pendingRange;
  late String _pendingCategoryId;
  late String _pendingAccountTypeId;
  late String _pendingOperatorId;
  bool _categoriesExpanded = false;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _pendingRange = widget.initialRange;
    _pendingCategoryId = widget.initialCategoryId;
    _pendingAccountTypeId = widget.initialAccountTypeId;
    _pendingOperatorId = widget.initialOperatorId;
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
      final accountChanged =
          _pendingAccountTypeId != widget.initialAccountTypeId;
      final operatorChanged = _pendingOperatorId != widget.initialOperatorId;

      if (rangeChanged) {
        await widget.onSelectedPeriodRange(range: _pendingRange);
      }
      if (categoryChanged) {
        await widget.onSelectedCategoryId(_pendingCategoryId);
      }
      if (accountChanged) {
        await widget.onSelectedAccountTypeId(_pendingAccountTypeId);
      }
      if (operatorChanged) {
        await widget.onSelectedOperatorId(_pendingOperatorId);
      }
      if (mounted) Get.back<void>();
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Filtros',
      backgroundColor: AppDesignColors.surface,
      titleTrailing: IconButton(
        tooltip: 'Cerrar',
        onPressed: () => Get.back<void>(),
        icon: Icon(Icons.close, color: AppDesignColors.onSurface),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
          accountTypeSection: HistorySalesFilterAccountTypeChips(
            selectedAccountTypeId: _pendingAccountTypeId,
            onSelected: (id) => setState(() => _pendingAccountTypeId = id),
          ),
          operatorSection: widget.showOperatorFilter
              ? HistorySalesFilterOperatorChips(
                  options: widget.operatorOptions,
                  selectedOperatorId: _pendingOperatorId,
                  onSelected: (id) => setState(() => _pendingOperatorId = id),
                )
              : null,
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
