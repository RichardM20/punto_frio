import 'package:punto_frio_donde_angel/core/utils/products/product_sale_price_rows.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_sale_prices_catalog_data.dart';

/// Fila aplanada de la tabla PDF del catálogo de precios de venta.
class ProductSalePricesCatalogTableRow {
  const ProductSalePricesCatalogTableRow({
    required this.productName,
    required this.presentationName,
    required this.mode,
    required this.prices,
  });

  final String productName;
  final String presentationName;
  final ProductPricingUiMode mode;
  final PresentationPriceRow prices;
}

/// Columnas de precio visibles en la tabla según los modos del catálogo.
class ProductSalePricesCatalogColumns {
  const ProductSalePricesCatalogColumns({
    required this.showSingle,
    required this.showAmbient,
    required this.showCold,
  });

  final bool showSingle;
  final bool showAmbient;
  final bool showCold;
}

/// Determina qué columnas de precio mostrar según los modos del catálogo.
ProductSalePricesCatalogColumns resolveCatalogTableColumns(
  List<ProductSalePricesSection> sections,
) {
  var showSingle = false;
  var showAmbient = false;
  var showCold = false;

  for (final section in sections) {
    switch (section.mode) {
      case ProductPricingUiMode.single:
        showSingle = true;
      case ProductPricingUiMode.coldOnly:
        showCold = true;
      case ProductPricingUiMode.ambientOnly:
        showAmbient = true;
      case ProductPricingUiMode.dual:
        showAmbient = true;
        showCold = true;
    }
  }

  return ProductSalePricesCatalogColumns(
    showSingle: showSingle,
    showAmbient: showAmbient,
    showCold: showCold,
  );
}

/// Expande secciones por producto en filas (una por presentación).
List<ProductSalePricesCatalogTableRow> flattenCatalogSections(
  List<ProductSalePricesSection> sections,
) {
  final rows = <ProductSalePricesCatalogTableRow>[];
  for (final section in sections) {
    for (final priceRow in section.rows) {
      rows.add(
        ProductSalePricesCatalogTableRow(
          productName: section.productName,
          presentationName: priceRow.name,
          mode: section.mode,
          prices: priceRow,
        ),
      );
    }
  }
  return rows;
}
