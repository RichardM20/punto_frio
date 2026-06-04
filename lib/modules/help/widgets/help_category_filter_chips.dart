import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/help/controllers/help_controller.dart';

/// Chips horizontales para filtrar artículos por categoría (módulo).
class HelpCategoryFilterChips extends GetView<HelpController> {
  const HelpCategoryFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final categories = controller.availableCategories;
      if (categories.isEmpty) {
        return const SizedBox.shrink();
      }

      final selected = controller.selectedCategory.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
        child: Row(
          spacing: 8,
          children: [
            _HelpCategoryChip(
              label: 'Todos',
              selected: selected == null,
              onTap: () => controller.selectCategory(null),
            ),
            for (final category in categories)
              _HelpCategoryChip(
                label: category.label,
                selected: selected == category,
                onTap: () => controller.selectCategory(category),
              ),
          ],
        ),
      );
    });
  }
}

class _HelpCategoryChip extends StatelessWidget {
  const _HelpCategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: selected
          ? AppDesignTextStyles.semiboldInter12(AppDesignColors.onSecondary)
          : AppDesignTextStyles.regularInter12(AppDesignColors.onSurface),
      selectedColor: AppDesignColors.secondary,
      backgroundColor: AppDesignColors.surface,
      side: BorderSide(
        color: selected
            ? AppDesignColors.secondary
            : AppDesignColors.borderChip,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}
