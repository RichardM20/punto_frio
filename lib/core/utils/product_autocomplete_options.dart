import 'package:punto_frio_donde_angel/data/models/models.dart';

import 'product_search_text.dart';

/// Límite por defecto de sugerencias cuando el campo está vacío.
const int kDefaultMaxAutocompleteEmptyQuery = 18;

/// Límite por defecto cuando hay texto de búsqueda.
const int kDefaultMaxAutocompleteFiltered = 40;

/// Filtra y ordena productos por nombre para [ProductAutocompleteField] / [RawAutocomplete].
///
/// Query vacía: primeros [maxWhenEmptyQuery] por orden alfabético.
/// Con texto: coincidencias con [foldSpanishSearch], priorizando prefijo.
Iterable<ProductModel> productsForAutocompleteOptions({
  required Iterable<ProductModel> products,
  required String query,
  int maxWhenEmptyQuery = kDefaultMaxAutocompleteEmptyQuery,
  int maxWhenFiltered = kDefaultMaxAutocompleteFiltered,
}) {
  final list = products.toList();
  final trimmed = query.trim();
  if (trimmed.isEmpty) {
    final sorted = List<ProductModel>.from(list)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return sorted.take(maxWhenEmptyQuery);
  }
  final fq = foldSpanishSearch(trimmed);
  final scored = list.where((p) {
    final name = foldSpanishSearch(p.name);
    return name.contains(fq);
  }).toList()
    ..sort((a, b) {
      final fa = foldSpanishSearch(a.name);
      final fb = foldSpanishSearch(b.name);
      final sa = fa.startsWith(fq) ? 0 : 1;
      final sb = fb.startsWith(fq) ? 0 : 1;
      if (sa != sb) return sa.compareTo(sb);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  return scored.take(maxWhenFiltered);
}
