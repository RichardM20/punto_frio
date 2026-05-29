import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

/// Normaliza un código leído por escáner o teclado.
String normalizeBarcodeInput(String raw) => raw.trim();

/// Coincidencia producto + presentación por código de barras.
class PresentationBarcodeMatch {
  const PresentationBarcodeMatch({
    required this.product,
    required this.presentation,
  });

  final ProductModel product;
  final SalePresentationModel presentation;
}

/// Busca producto y presentación por código exacto (case-insensitive).
PresentationBarcodeMatch? findPresentationByBarcode(
  List<ProductModel> products,
  String rawCode,
) {
  final code = normalizeBarcodeInput(rawCode);
  if (code.isEmpty) return null;
  final lower = code.toLowerCase();
  for (final product in products) {
    for (final presentation in product.salePresentations) {
      final b = presentation.barcode?.trim() ?? '';
      if (b.isNotEmpty && b.toLowerCase() == lower) {
        return PresentationBarcodeMatch(
          product: product,
          presentation: presentation,
        );
      }
    }
  }
  return null;
}

/// @deprecated Use [findPresentationByBarcode].
ProductModel? findProductByBarcode(
  List<ProductModel> products,
  String rawCode,
) => findPresentationByBarcode(products, rawCode)?.product;
