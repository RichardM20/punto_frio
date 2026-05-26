import 'package:punto_frio_donde_angel/core/utils/products/product_search_text.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sale_description_display.dart';

/// Indica si una venta coincide con [rawQuery] por nombre de producto en su descripción.
///
/// La cabecera guarda líneas `Nx nombre`; se evalúa cada [SaleDescriptionLine.name]
/// con [foldSpanishSearch]. Si no hay líneas parseables, se busca en el texto completo.
bool saleMatchesProductNameSearch(String saleDescription, String rawQuery) {
  final q = foldSpanishSearch(rawQuery.trim());
  if (q.isEmpty) return true;

  final lines = parseSaleDescription(saleDescription);
  if (lines.isEmpty) {
    return foldSpanishSearch(saleDescription).contains(q);
  }

  return lines.any((line) => foldSpanishSearch(line.name).contains(q));
}
