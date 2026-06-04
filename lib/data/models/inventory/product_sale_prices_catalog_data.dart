import 'package:punto_frio_donde_angel/core/utils/products/product_sale_price_rows.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';

/// Datos para export PDF de lista de precios de venta al cliente final.
class ProductSalePricesCatalogData {
  const ProductSalePricesCatalogData({
    required this.generatedAt,
    this.businessDisplayName = '',
    required this.sections,
  });

  final DateTime generatedAt;
  final String businessDisplayName;
  final List<ProductSalePricesSection> sections;
}

/// Bloque PDF por producto: nombre, modo de precio y filas de presentación.
class ProductSalePricesSection {
  const ProductSalePricesSection({
    required this.productName,
    required this.mode,
    required this.rows,
  });

  final String productName;
  final ProductPricingUiMode mode;
  final List<PresentationPriceRow> rows;
}
