import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/help/controllers/help_controller.dart';
import 'package:punto_frio_donde_angel/modules/help/widgets/help_article_card.dart';
import 'package:punto_frio_donde_angel/modules/help/widgets/help_category_filter_chips.dart';
import 'package:punto_frio_donde_angel/modules/help/widgets/help_empty_search_state.dart';

/// Pantalla de ayuda con buscador y artículos expandibles por función de la app.
class HelpPage extends GetView<HelpController> {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda')),
      body: ResponsivePageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
              child: CustomTextField(
                controller: controller.searchController,
                hintText: 'Buscar por función, ej. Deudores, venta…',
                icon: Icons.search,
                suffixIcon: Obx(
                  () => controller.hasSearchQuery.value
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: controller.clearSearch,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
            const HelpCategoryFilterChips(),
            Expanded(
              child: Obx(() {
                final items = controller.filtered;
                final query = controller.searchQuery.value.trim();
                final hasCategory = controller.selectedCategory.value != null;

                if (items.isEmpty && (query.isNotEmpty || hasCategory)) {
                  return HelpEmptySearchState(
                    query: query,
                    onSuggestionTap: (s) {
                      controller.searchController.text = s;
                    },
                  );
                }

                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No hay artículos de ayuda para tu rol en este momento.',
                        textAlign: TextAlign.center,
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                final expandFirst = controller.hasSearchQuery.value;

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return HelpArticleCard(
                      article: items[index],
                      initiallyExpanded: expandFirst && index == 0,
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
