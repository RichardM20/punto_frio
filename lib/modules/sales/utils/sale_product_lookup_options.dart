import 'package:punto_frio_donde_angel/core/utils/products/presentation_barcode_lookup.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_autocomplete_options.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Opción del dropfield de ventas: producto y presentación opcional.
class SaleProductLookupOption {
  const SaleProductLookupOption({
    required this.product,
    this.presentationId,
    this.presentationName,
    this.matchedByBarcode = false,
  });

  final ProductModel product;
  final String? presentationId;
  final String? presentationName;
  final bool matchedByBarcode;

  String get displayLabel {
    if (presentationName != null && presentationName!.trim().isNotEmpty) {
      return '${product.name} — ${presentationName!.trim()}';
    }
    return product.name;
  }

  String get optionKey =>
      '${product.id}|${presentationId ?? ''}|$matchedByBarcode';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleProductLookupOption &&
          runtimeType == other.runtimeType &&
          optionKey == other.optionKey;

  @override
  int get hashCode => optionKey.hashCode;
}

/// Opciones de búsqueda por nombre y por código de barras de presentación.
List<SaleProductLookupOption> saleProductLookupOptions({
  required List<ProductModel> products,
  required String query,
  int maxWhenFiltered = 8,
}) {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return const [];

  final out = <SaleProductLookupOption>[];
  final seen = <String>{};

  void add(SaleProductLookupOption option) {
    if (seen.add(option.optionKey)) out.add(option);
  }

  for (final product in productsForAutocompleteOptions(
    products: products,
    query: trimmed,
    maxWhenEmptyQuery: 0,
    maxWhenFiltered: maxWhenFiltered,
  )) {
    add(SaleProductLookupOption(product: product));
  }

  final barcodeLower = normalizeBarcodeInput(trimmed).toLowerCase();
  if (barcodeLower.isNotEmpty) {
    for (final product in products) {
      for (final presentation in product.salePresentations) {
        final b = presentation.barcode?.trim() ?? '';
        if (b.isEmpty) continue;
        if (b.toLowerCase() != barcodeLower) continue;
        add(
          SaleProductLookupOption(
            product: product,
            presentationId: presentation.id,
            presentationName: presentation.name,
            matchedByBarcode: true,
          ),
        );
      }
    }
  }

  return out.length > maxWhenFiltered
      ? out.sublist(0, maxWhenFiltered)
      : out;
}

/// Convierte un match de escáner en opción de lookup.
SaleProductLookupOption saleProductLookupOptionFromBarcodeMatch(
  PresentationBarcodeMatch match,
) {
  return SaleProductLookupOption(
    product: match.product,
    presentationId: match.presentation.id,
    presentationName: match.presentation.name,
    matchedByBarcode: true,
  );
}
