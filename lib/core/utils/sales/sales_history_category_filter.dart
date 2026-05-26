import 'package:punto_frio_donde_angel/core/catalog/product_category_catalog.dart';

/// Valor de [HistoryController.selectedCategoryId] = sin filtro (todas las categorías).
const String kSalesHistoryCategoryAll = '';

/// Categorías visibles en la franja horizontal (sin contar «Ver más»).
const int kSalesHistoryCategoryChipPreviewCount = 4;

/// Categorías visibles en el sheet de filtros antes de expandir «Ver más».
const int kSalesHistoryFilterSheetCategoryPreviewCount = 5;

/// Primeras [kSalesHistoryCategoryChipPreviewCount] entradas del catálogo para chips rápidos.
List<ProductCategoryEntry> salesHistoryCategoryChipPreview() {
  if (kProductCategories.length <= kSalesHistoryCategoryChipPreviewCount) {
    return List<ProductCategoryEntry>.from(kProductCategories);
  }
  return kProductCategories
      .take(kSalesHistoryCategoryChipPreviewCount)
      .toList(growable: false);
}

/// Primeras [kSalesHistoryFilterSheetCategoryPreviewCount] del catálogo (sheet filtros).
List<ProductCategoryEntry> salesHistoryFilterSheetCategoryPreview() {
  if (kProductCategories.length <=
      kSalesHistoryFilterSheetCategoryPreviewCount) {
    return List<ProductCategoryEntry>.from(kProductCategories);
  }
  return kProductCategories
      .take(kSalesHistoryFilterSheetCategoryPreviewCount)
      .toList(growable: false);
}

/// Resto del catálogo tras el preview del sheet de filtros.
List<ProductCategoryEntry> salesHistoryFilterSheetCategoryOverflow() {
  if (kProductCategories.length <=
      kSalesHistoryFilterSheetCategoryPreviewCount) {
    return const [];
  }
  return kProductCategories
      .skip(kSalesHistoryFilterSheetCategoryPreviewCount)
      .toList(growable: false);
}

/// Si la categoría seleccionada está fuera del preview, el sheet debe abrir expandido.
bool salesHistoryCategoryRequiresExpandedPreview(String categoryId) {
  if (categoryId == kSalesHistoryCategoryAll) return false;
  return salesHistoryFilterSheetCategoryOverflow().any(
    (c) => c.id == categoryId,
  );
}
