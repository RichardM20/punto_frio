import 'package:punto_frio_donde_angel/core/utils/products/product_search_text.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debtor_model.dart';

/// Límite por defecto de sugerencias al buscar deudor por nombre o teléfono.
const int kDefaultMaxDebtorAutocompleteFiltered = 8;

/// Filtra y ordena deudores para el dropfield de alta de fiado.
///
/// Query vacía: sin sugerencias (el usuario debe escribir para buscar).
/// Con texto: coincidencias en nombre o teléfono con [foldSpanishSearch],
/// priorizando prefijo en el nombre.
List<DebtorModel> debtorsForAutocompleteOptions({
  required Iterable<DebtorModel> debtors,
  required String query,
  int maxWhenFiltered = kDefaultMaxDebtorAutocompleteFiltered,
}) {
  final list = debtors.toList();
  final trimmed = query.trim();
  if (trimmed.isEmpty) return const [];

  final fq = foldSpanishSearch(trimmed);
  final scored = list.where((d) {
    final name = foldSpanishSearch(d.name);
    final phone = foldSpanishSearch(d.phone);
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
