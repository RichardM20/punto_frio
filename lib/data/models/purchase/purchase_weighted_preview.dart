import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/weighted_average_pricing.dart';

/// Efecto esperado sobre precios de venta en la vista previa de compra (misma lógica
/// que [maybeWeightedPricingAfterPurchase] en servidor).
enum PurchaseWeightedPreviewRetailEffect {
  /// El promedio no modifica `costPerBoxCOP` respecto al producto actual.
  noCostChange,

  /// Cambia el costo por caja; no se escribirán precios (switch desactivado o umbral COP).
  costOnly,

  /// Cambia costo y se persistirán las seis celdas de `prices`.
  pricesRecalculated,
}

/// Una fila de vista previa por `productId` agregado en el carrito de compra.
///
/// Construida con [buildWeightedPurchasePreview] usando stock y costo **actuales**
/// del inventario en pantalla (pueden diferir del servidor si hubo cambios concurrentes).
class PurchaseWeightedPreviewRow {
  /// Crea una fila de preview alineada con la transacción de compra.
  const PurchaseWeightedPreviewRow({
    required this.productId,
    required this.productName,
    required this.purchaseTotalUnits,
    required this.stockUnitsBefore,
    required this.previousCostPerBoxCOP,
    required this.newCostPerBoxCOP,
    required this.previousPrices,
    required this.retailEffect,
    this.newPricesByKey,
    required this.previousPresentations,
    this.newPresentations,
    required this.pricingUiMode,
    required this.baseUnitType,
  });

  final String productId;
  final String productName;
  final int purchaseTotalUnits;
  final int stockUnitsBefore;
  final int previousCostPerBoxCOP;
  final int newCostPerBoxCOP;
  final Map<String, int> previousPrices;
  final PurchaseWeightedPreviewRetailEffect retailEffect;

  /// Claves `presentation_temperature` → precio sugerido nuevo; solo si [retailEffect] es
  /// [PurchaseWeightedPreviewRetailEffect.pricesRecalculated].
  final Map<String, int>? newPricesByKey;

  /// Presentaciones del producto antes de la compra.
  final List<SalePresentationModel> previousPresentations;

  /// Presentaciones con precios recalculados; `null` si solo costo o sin cambio.
  final List<SalePresentationModel>? newPresentations;

  /// Modo de pricing del producto (single/dual/coldOnly/ambientOnly).
  final ProductPricingUiMode pricingUiMode;

  /// `unidad` | `gramos` | `mililitros` — para labels de costo en la UI.
  final String baseUnitType;

  /// Etiqueta corta del costo de referencia: "POR CAJA", "POR LITRO", "POR KILO".
  String get costReferenceLabel => switch (baseUnitType) {
    'mililitros' => 'POR LITRO',
    'gramos' => 'POR KILO',
    _ => 'POR CAJA',
  };

  /// Sufijo de unidad base para stock: "u.", "ml", "g".
  String get stockUnitSuffix => switch (baseUnitType) {
    'mililitros' => 'ml',
    'gramos' => 'g',
    _ => 'u.',
  };
}

/// Arma la vista previa local de costo/precios por producto **antes** de confirmar compra.
///
/// [aggregated] — mismos totales que usa [PurchaseFirestoreService.registerPurchase]
/// vía agregación de líneas del carrito.
///
/// [productById] — snapshot actual por id (p. ej. desde [InventoryController.products]);
/// si falta un id, el llamador debe haber rellenado con el `ProductModel` del carrito.
///
/// [applyRetailPricesByProductId] y [minCostDeltaForRetailPrices] deben coincidir con
/// [RegisterPurchaseParams.applyWeightedRetailPricesByProductId] y el umbral enviado al servicio.
/// Id ausente en el mapa → se asume `true`.
List<PurchaseWeightedPreviewRow> buildWeightedPurchasePreview({
  required Map<String, ({int totalUnits, int totalLineCostCop})> aggregated,
  required Map<String, ProductModel> productById,
  Map<String, bool> applyRetailPricesByProductId = const {},
  required int minCostDeltaForRetailPrices,
}) {
  final out = <PurchaseWeightedPreviewRow>[];
  for (final entry in aggregated.entries) {
    final id = entry.key;
    final totals = entry.value;
    final live = productById[id];
    if (live == null) continue;

    final applyRetail = applyRetailPricesByProductId[id] ?? true;
    final outcome = maybeWeightedPricingAfterPurchase(
      productFromDoc: live,
      stockUnitsBefore: live.stockUnits,
      purchaseTotalUnits: totals.totalUnits,
      purchaseTotalLineCostCop: totals.totalLineCostCop,
      applyRetailPricesFromWeightedCost: applyRetail,
      minCostPerBoxDeltaCopForRetailPrices: minCostDeltaForRetailPrices,
    );

    final livePresentations =
        List<SalePresentationModel>.from(live.salePresentations);
    final mode = live.pricingUiMode;

    if (outcome == null) {
      out.add(
        PurchaseWeightedPreviewRow(
          productId: id,
          productName: live.name,
          purchaseTotalUnits: totals.totalUnits,
          stockUnitsBefore: live.stockUnits,
          previousCostPerBoxCOP: live.costPerBoxCOP,
          newCostPerBoxCOP: live.costPerBoxCOP,
          previousPrices: Map<String, int>.from(live.prices),
          retailEffect: PurchaseWeightedPreviewRetailEffect.noCostChange,
          newPricesByKey: null,
          previousPresentations: livePresentations,
          newPresentations: null,
          pricingUiMode: mode,
          baseUnitType: live.baseUnitType,
        ),
      );
    } else {
      final full = outcome.newPricesMap != null;
      out.add(
        PurchaseWeightedPreviewRow(
          productId: id,
          productName: live.name,
          purchaseTotalUnits: totals.totalUnits,
          stockUnitsBefore: live.stockUnits,
          previousCostPerBoxCOP: live.costPerBoxCOP,
          newCostPerBoxCOP: outcome.newCostPerBoxCOP,
          previousPrices: Map<String, int>.from(live.prices),
          retailEffect: full
              ? PurchaseWeightedPreviewRetailEffect.pricesRecalculated
              : PurchaseWeightedPreviewRetailEffect.costOnly,
          newPricesByKey: outcome.newPricesMap,
          previousPresentations: livePresentations,
          newPresentations: outcome.newSalePresentations,
          pricingUiMode: mode,
          baseUnitType: live.baseUnitType,
        ),
      );
    }
  }
  out.sort((a, b) => a.productName.compareTo(b.productName));
  return out;
}
