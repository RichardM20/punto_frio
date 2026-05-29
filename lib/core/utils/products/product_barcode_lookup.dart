import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Normaliza un código leído por escáner o teclado.
String normalizeBarcodeInput(String raw) => raw.trim();

/// Busca un producto por código de barras exacto (case-insensitive).
ProductModel? findProductByBarcode(
  List<ProductModel> products,
  String rawCode,
) {
  final code = normalizeBarcodeInput(rawCode);
  if (code.isEmpty) return null;
  final lower = code.toLowerCase();
  for (final p in products) {
    final b = p.barcode?.trim() ?? '';
    if (b.isNotEmpty && b.toLowerCase() == lower) return p;
  }
  return null;
}
