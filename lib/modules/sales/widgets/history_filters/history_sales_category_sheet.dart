import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/history_filters/sales_history_category_chip.dart';

/// Bottom sheet con todas las categorías del catálogo (uso puntual fuera del sheet principal).
Future<void> showSalesHistoryCategorySheet({
  required String selectedCategoryId,
  required Future<void> Function(String categoryId) onSelected,
}) {
  return Get.bottomSheet<void>(
    _SalesHistoryCategorySheet(
      selectedCategoryId: selectedCategoryId,
      onSelected: onSelected,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

class _SalesHistoryCategorySheet extends StatelessWidget {
  const _SalesHistoryCategorySheet({
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final String selectedCategoryId;
  final Future<void> Function(String categoryId) onSelected;

  Future<void> _select(String categoryId) async {
    Get.back<void>();
    await onSelected(categoryId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxH = MediaQuery.sizeOf(context).height * 0.55;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Filtrar por categoría',
      backgroundColor: AppDesignTokens.surface,
      titleTrailing: IconButton(
        tooltip: 'Cerrar',
        onPressed: () => Get.back<void>(),
        icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Mismo catálogo que Configurar producto. Se listan ventas del '
              'periodo con al menos un producto de la categoría.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SalesHistoryCategoryChip(
                  label: 'Todas las categorías',
                  selected: selectedCategoryId == kSalesHistoryCategoryAll,
                  onTap: () => _select(kSalesHistoryCategoryAll),
                ),
                for (final cat in kProductCategories)
                  SalesHistoryCategoryChip(
                    label: cat.label,
                    selected: selectedCategoryId == cat.id,
                    onTap: () => _select(cat.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
