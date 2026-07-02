import 'package:punto_frio_donde_angel/core/utils/products/presentation_pricing_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

/// Umbral mínimo (COP en **costo de referencia**) para **recalcular precios de venta**
/// tras una compra. Si el cambio es menor, se persiste el costo promedio pero **no**
/// se actualizan `sale_presentations`.
///
/// Usar `0` en [maybeWeightedPricingAfterPurchase] para desactivar el filtro (cualquier
/// cambio dispara precios, si [applyRetailPricesFromWeightedCost] es true).
const int kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices = 500;

/// Costo por unidad base vigente antes del promedio (v2 o legacy en lectura).
num effectiveCostPerBaseUnitCop(ProductModel product) {
  if (product.costPerBaseUnitCop > 0) return product.costPerBaseUnitCop;
  if (product.costPerBoxCOP <= 0) return 0;
  return costPerBaseUnitFromPresentationCost(
    costPresentationCop: product.costPerBoxCOP,
    referenceConversionFactor: product.legacyBoxConversionFactor,
  );
}

/// Costo COP por **unidad base** tras un ingreso de compra, con promedio ponderado
/// respecto al stock previo y al costo referencial.
///
/// **Fórmula:** \(C_{\text{nuevo}} = (S \cdot C_u + L) / (S + U)\), redondeo a 2 decimales.
///
/// **Política si no había costo** (`costPerUnitBefore == 0`): `C_u = 0`.
num weightedBaseUnitCostCop({
  required int stockUnitsBefore,
  required num costPerUnitBefore,
  required int purchaseLineTotalCop,
  required int purchaseUnits,
}) {
  if (purchaseUnits <= 0) {
    throw ArgumentError.value(
      purchaseUnits,
      'purchaseUnits',
      'must be positive',
    );
  }
  final numerator = stockUnitsBefore * costPerUnitBefore + purchaseLineTotalCop;
  final denom = stockUnitsBefore + purchaseUnits;
  return ((numerator / denom) * 100).round() / 100;
}

/// Recalcula precios de [SalePresentationModel] tras un cambio de costo base,
/// preservando el **margen original** (calculado entre el precio actual y el costo
/// actual del producto) y aplicándolo al nuevo costo.
///
/// Respeta `priceIsManual*` por canal.
List<SalePresentationModel> buildSuggestedSalePresentations(
  ProductModel base,
  num newCostPerBaseUnitCop,
) {
  final oldCostPerBase = effectiveCostPerBaseUnitCop(base);
  if (newCostPerBaseUnitCop <= 0 ||
      oldCostPerBase <= 0 ||
      base.salePresentations.isEmpty) {
    return List<SalePresentationModel>.from(base.salePresentations);
  }

  final mode = base.pricingUiMode;
  return base.salePresentations.map((p) {
    final oldCost = p.costPresentationCop(oldCostPerBase);
    final newCost = p.costPresentationCop(newCostPerBaseUnitCop);
    if (oldCost <= 0 || newCost <= 0) return p;

    int adjusted(int oldPrice, bool isManual) {
      if (isManual || oldPrice <= 0) return oldPrice;
      final margin = marginPercentFromSalePrice(
        salePriceCop: oldPrice,
        costPresentationCop: oldCost,
      );
      return ProductModel.suggestedPriceFromCostAndMarginPercent(
        newCost,
        margin,
      );
    }

    switch (mode) {
      case ProductPricingUiMode.single:
        return p.copyWith(
          priceSingleCop: adjusted(p.priceSingleCop, p.priceIsManualSingle),
        );
      case ProductPricingUiMode.coldOnly:
        return p.copyWith(
          priceColdCop: adjusted(p.priceColdCop, p.priceIsManualCold),
        );
      case ProductPricingUiMode.ambientOnly:
        return p.copyWith(
          priceAmbientCop: adjusted(
            p.priceAmbientCop,
            p.priceIsManualAmbient,
          ),
        );
      case ProductPricingUiMode.dual:
        return p.copyWith(
          priceColdCop: adjusted(p.priceColdCop, p.priceIsManualCold),
          priceAmbientCop: adjusted(
            p.priceAmbientCop,
            p.priceIsManualAmbient,
          ),
        );
    }
  }).toList();
}

/// Resultado del promedio ponderado: nuevo costo base y, opcionalmente,
/// `sale_presentations` recalculadas.
class WeightedPurchasePricingOutcome {
  const WeightedPurchasePricingOutcome({
    required this.newCostPerBaseUnitCop,
    this.newSalePresentations,
    this.newCostReferenceInputCop,
  });

  /// Nuevo `cost_per_base_unit_cop` tras el promedio.
  final num newCostPerBaseUnitCop;

  /// Presentaciones con precios recalculados; `null` si solo costo.
  final List<SalePresentationModel>? newSalePresentations;

  /// Costo en la presentación de referencia, alineado con [newCostPerBaseUnitCop].
  final int? newCostReferenceInputCop;
}

/// Si el promedio ponderado implica un costo base distinto al actual, devuelve
/// [WeightedPurchasePricingOutcome]; si no, `null` (solo sube stock).
///
/// [applyRetailPricesFromWeightedCost]: si es `false`, [newSalePresentations] queda
/// `null` (solo se persiste costo; precios de venta intactos).
///
/// [minCostPerBoxDeltaCopForRetailPrices]: si &gt; 0 y `|Δ costo referencia|` es menor,
/// se persiste el nuevo costo pero **no** `sale_presentations`. Con `0` no aplica filtro.
///
/// [productFromDoc] debe reflejar el snapshot **antes** del incremento de stock.
WeightedPurchasePricingOutcome? maybeWeightedPricingAfterPurchase({
  required ProductModel productFromDoc,
  required int stockUnitsBefore,
  required int purchaseTotalUnits,
  required int purchaseTotalLineCostCop,
  bool applyRetailPricesFromWeightedCost = true,
  int minCostPerBoxDeltaCopForRetailPrices =
      kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices,
}) {
  if (purchaseTotalUnits <= 0) return null;

  final oldBase = effectiveCostPerBaseUnitCop(productFromDoc);
  final newBase = weightedBaseUnitCostCop(
    stockUnitsBefore: stockUnitsBefore,
    costPerUnitBefore: oldBase,
    purchaseLineTotalCop: purchaseTotalLineCostCop,
    purchaseUnits: purchaseTotalUnits,
  );
  if (newBase == oldBase) return null;

  final refFactor = costReferenceConversionFactor(
    baseUnitType: productFromDoc.baseUnitType,
    costReferenceTemplateId: productFromDoc.costReferenceTemplateId,
    unitsPerBox: productFromDoc.effectiveUnitsPerBox,
    salePresentations: productFromDoc.salePresentations,
  );
  final newRefInput = presentationCostCop(
    costPerBaseUnitCop: newBase,
    conversionFactor: refFactor,
  );

  List<SalePresentationModel>? newPresentations;
  if (applyRetailPricesFromWeightedCost) {
    final oldRef = costReferencePresentationCop(product: productFromDoc);
    final delta = (newRefInput - oldRef).abs();
    if (minCostPerBoxDeltaCopForRetailPrices <= 0 ||
        delta >= minCostPerBoxDeltaCopForRetailPrices) {
      newPresentations = buildSuggestedSalePresentations(
        productFromDoc,
        newBase,
      );
    }
  }

  return WeightedPurchasePricingOutcome(
    newCostPerBaseUnitCop: newBase,
    newSalePresentations: newPresentations,
    newCostReferenceInputCop: newRefInput,
  );
}

/// @Deprecated Usar [weightedBaseUnitCostCop]. Mantenido para tests legacy.
@Deprecated('Use weightedBaseUnitCostCop with costPerUnitBefore')
int weightedUnitCostCop({
  required int stockUnitsBefore,
  required int costPerBoxCOPBefore,
  required int purchaseLineTotalCop,
  required int purchaseUnits,
  int unitsPerBox = 24,
}) {
  final upb = ProductModel.normalizeStoredUnitsPerBox(unitsPerBox);
  final cu = costPerBoxCOPBefore > 0 ? costPerBoxCOPBefore ~/ upb : 0;
  return weightedBaseUnitCostCop(
    stockUnitsBefore: stockUnitsBefore,
    costPerUnitBefore: cu,
    purchaseLineTotalCop: purchaseLineTotalCop,
    purchaseUnits: purchaseUnits,
  ).round();
}

/// @Deprecated Usar costo base directamente.
@Deprecated('Use cost_per_base_unit_cop')
int costPerBoxCOPFromUnitCostCop(int unitCostCop, {int unitsPerBox = 24}) {
  final upb = ProductModel.normalizeStoredUnitsPerBox(unitsPerBox);
  return unitCostCop * upb;
}
