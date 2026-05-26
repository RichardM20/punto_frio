import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/utils/products/configurable_sale_line_utils.dart';
import 'package:punto_frio_donde_angel/data/models/debt/create_debt_line_input.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_line_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

/// Subtítulo de línea en borrador de fiado.
String createDebtLineSubtitle(CreateDebtLineInput line) {
  final pres = line.presentationDisplayName;
  final temp = saleTemperatureLabelForDisplay(
    product: line.product,
    temperature: line.temperature,
  );
  return '$pres · $temp';
}

/// Subtítulo de línea persistida (detalle / listados).
String debtLineModelSubtitle(DebtLineModel line) {
  return '${line.presentationLabel} · ${line.temperature.label}';
}

/// Productos elegibles para fiado.
List<ProductModel> configurableProductsForDebt(Iterable<ProductModel> products) {
  return products.where(isConfigurableSaleProduct).toList();
}

/// Stock en unidad base para listados de fiado.
String debtProductStockLabel(ProductModel product) {
  final unit = stockTotalBaseLabel(product.baseUnitType).toLowerCase();
  return '${product.stockUnits} $unit';
}
