import 'package:punto_frio_donde_angel/core/utils/products/product_search_text.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_model.dart';

/// Límite por defecto de sugerencias al buscar proveedor por nombre o teléfono.
const int kDefaultMaxSupplierAutocompleteFiltered = 8;

/// Filtra y ordena proveedores para el dropfield de compra.
List<SupplierModel> suppliersForAutocompleteOptions({
  required Iterable<SupplierModel> suppliers,
  required String query,
  int maxWhenFiltered = kDefaultMaxSupplierAutocompleteFiltered,
}) {
  final list = suppliers.toList();
  final trimmed = query.trim();
  if (trimmed.isEmpty) return const [];

  final fq = foldSpanishSearch(trimmed);
  final scored = list.where((s) {
    final name = foldSpanishSearch(s.name);
    final phone = foldSpanishSearch(s.phone);
    return name.contains(fq) || phone.contains(fq);
  }).toList()
    ..sort((a, b) {
      final fa = foldSpanishSearch(a.name);
      final fb = foldSpanishSearch(b.name);
      final sa = fa.startsWith(fq) ? 0 : 1;
      final sb = fb.startsWith(fq) ? 0 : 1;
      if (sa != sb) return sa.compareTo(sb);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  return scored.length > maxWhenFiltered
      ? scored.sublist(0, maxWhenFiltered)
      : scored;
}
