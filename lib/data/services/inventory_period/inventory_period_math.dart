import 'package:punto_frio_donde_angel/core/utils/products/configurable_sale_line_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_detail_model.dart';

/// Resultado de cálculo por producto (sin I/O).
class InventoryPeriodLineComputation {
  const InventoryPeriodLineComputation({
    required this.productId,
    required this.productName,
    required this.openingUnits,
    required this.purchasedUnits,
    required this.closingUnits,
    required this.inferredSoldUnits,
    required this.referenceSalePricePerUnitCop,
    required this.referenceCostPerUnitCop,
    required this.inferredRevenueCop,
    required this.inferredCmvCop,
    required this.inferredMarginCop,
    required this.hasCountAnomaly,
    required this.missingSalePrice,
  });

  final String productId;
  final String productName;
  final int openingUnits;
  final int purchasedUnits;
  final int closingUnits;
  final int inferredSoldUnits;
  final int referenceSalePricePerUnitCop;
  final int referenceCostPerUnitCop;
  final int inferredRevenueCop;
  final int inferredCmvCop;
  final int inferredMarginCop;
  final bool hasCountAnomaly;
  final bool missingSalePrice;
}

/// Agrega unidades compradas por `productId` desde líneas de detalle.
Map<String, int> aggregatePurchasedUnitsByProduct(
  Iterable<PurchaseDetailModel> details,
) {
  final out = <String, int>{};
  for (final d in details) {
    final id = d.productId.trim();
    if (id.isEmpty) continue;
    out[id] = (out[id] ?? 0) + d.unitsAdded;
  }
  return out;
}

/// Precio de venta referencia por unidad base: presentación de menor factor.
int? referenceSalePricePerBaseUnitCop(ProductModel product) {
  if (!isConfigurableSaleProduct(product)) return null;
  SalePresentationModel? smallest;
  for (final p in product.salePresentations) {
    if (smallest == null || p.conversionFactor < smallest.conversionFactor) {
      smallest = p;
    }
  }
  if (smallest == null || smallest.conversionFactor <= 0) return null;
  final temp = defaultTemperatureForSale(product);
  final presentationPrice = salePriceCopForPresentation(
    presentation: smallest,
    mode: product.pricingUiMode,
    temperature: temp,
  );
  if (presentationPrice <= 0) return null;
  return presentationPrice ~/ smallest.conversionFactor;
}

/// `inferredSold = opening + purchased − closing`; ingresos solo si ≥ 0.
InventoryPeriodLineComputation computeInventoryPeriodLine({
  required String productId,
  required String productName,
  required int openingUnits,
  required int purchasedUnits,
  required int closingUnits,
  required ProductModel? product,
}) {
  final inferredSold = openingUnits + purchasedUnits - closingUnits;
  final hasAnomaly = inferredSold < 0;
  final sellableUnits = inferredSold < 0 ? 0 : inferredSold;
  final refPrice = product != null
      ? referenceSalePricePerBaseUnitCop(product)
      : null;
  final missingPrice = refPrice == null && sellableUnits > 0;
  final unitPrice = refPrice ?? 0;
  final unitCost = product?.costPerUnitFromBox ?? 0;
  final revenue = sellableUnits * unitPrice;
  final cmv = sellableUnits * unitCost;
  return InventoryPeriodLineComputation(
    productId: productId,
    productName: productName,
    openingUnits: openingUnits,
    purchasedUnits: purchasedUnits,
    closingUnits: closingUnits,
    inferredSoldUnits: inferredSold,
    referenceSalePricePerUnitCop: unitPrice,
    referenceCostPerUnitCop: unitCost,
    inferredRevenueCop: revenue,
    inferredCmvCop: cmv,
    inferredMarginCop: revenue - cmv,
    hasCountAnomaly: hasAnomaly,
    missingSalePrice: missingPrice,
  );
}

/// Totales del periodo a partir de líneas calculadas.
({
  int totalInferredRevenueCop,
  int totalInferredCmvCop,
  int grossMarginCop,
  int netMarginCop,
  int totalInferredSoldUnits,
  int anomalyProductCount,
})
inventoryPeriodTotalsFromLines({
  required List<InventoryPeriodLineComputation> lines,
  required int periodDiscountCop,
}) {
  var revenue = 0;
  var cmv = 0;
  var soldUnits = 0;
  var anomalies = 0;
  for (final line in lines) {
    revenue += line.inferredRevenueCop;
    cmv += line.inferredCmvCop;
    if (line.inferredSoldUnits > 0) {
      soldUnits += line.inferredSoldUnits;
    }
    if (line.hasCountAnomaly) anomalies++;
  }
  final gross = revenue - cmv;
  final discount = periodDiscountCop < 0 ? 0 : periodDiscountCop;
  return (
    totalInferredRevenueCop: revenue,
    totalInferredCmvCop: cmv,
    grossMarginCop: gross,
    netMarginCop: gross - discount,
    totalInferredSoldUnits: soldUnits,
    anomalyProductCount: anomalies,
  );
}

/// Días calendario inclusivos entre apertura y cierre.
int inventoryPeriodDaysInclusive(DateTime openedAt, DateTime closedAt) {
  final start = DateTime(openedAt.year, openedAt.month, openedAt.day);
  final end = DateTime(closedAt.year, closedAt.month, closedAt.day);
  final diff = end.difference(start).inDays;
  return diff < 0 ? 0 : diff + 1;
}
