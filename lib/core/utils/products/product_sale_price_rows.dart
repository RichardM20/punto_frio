import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';

/// Fila de tabla de precios de venta al cliente (presentación × canal).
class PresentationPriceRow {
  const PresentationPriceRow({
    required this.name,
    this.priceSingle = 0,
    this.priceAmbient = 0,
    this.priceCold = 0,
  });

  final String name;
  final int priceSingle;
  final int priceAmbient;
  final int priceCold;
}

/// Construye filas desde [ProductModel.salePresentations].
List<PresentationPriceRow> buildPresentationPriceRows(ProductModel product) {
  return product.salePresentations.map((p) {
    return PresentationPriceRow(
      name: p.name,
      priceSingle: p.priceSingleCop,
      priceAmbient: p.priceAmbientCop,
      priceCold: p.priceColdCop,
    );
  }).toList();
}

/// `true` si el producto tiene al menos un precio de venta > 0 en columnas del modo.
bool productHasSellableRetailPrices(ProductModel product) {
  if (product.salePresentations.isEmpty) return false;
  final mode = product.pricingUiMode;
  for (final row in buildPresentationPriceRows(product)) {
    if (_rowHasSellablePrice(row, mode)) return true;
  }
  return false;
}

bool _rowHasSellablePrice(
  PresentationPriceRow row,
  ProductPricingUiMode mode,
) {
  switch (mode) {
    case ProductPricingUiMode.single:
      return row.priceSingle > 0;
    case ProductPricingUiMode.coldOnly:
      return row.priceCold > 0;
    case ProductPricingUiMode.ambientOnly:
      return row.priceAmbient > 0;
    case ProductPricingUiMode.dual:
      return row.priceCold > 0 || row.priceAmbient > 0;
  }
}
