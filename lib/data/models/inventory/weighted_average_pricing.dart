import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';

/// Umbral mínimo (COP en **costo por caja**) para **recalcular precios de venta**
/// tras una compra. Si el cambio de `costPerBoxCOP` es menor, se sigue persistiendo
/// el costo promedio pero **no** se escribe el mapa `prices` (fase C del roadmap).
///
/// Usar `0` en [maybeWeightedPricingAfterPurchase] para desactivar el filtro (cualquier
/// cambio de caja dispara precios, si [applyRetailPricesFromWeightedCost] es true).
const int kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices = 500;

/// Costo COP por **unidad mínima** tras un ingreso de compra, con promedio ponderado
/// respecto al stock previo y al costo referencial en caja.
///
/// **Fórmula:** \(C_{\text{nuevo}} = (S \cdot C_u + L) / (S + U)\) en enteros, con
/// redondeo **mitad hacia arriba** al dividir por \(S+U\): `(numerator + denom~/2) ~/ denom`.
///
/// **Política si no había costo en producto** (`costPerBoxCOPBefore == 0`): se usa
/// `C_u = 0` (stock “sin costo” mezclado con la compra; coherente con [ProductModel.costPerUnitFromBox]).
///
/// **Parámetros:**
/// - [stockUnitsBefore] — `S`, unidades en inventario antes del `increment` de esta compra.
/// - [costPerBoxCOPBefore] — costo por caja actual; `C_u = costPerBoxCOPBefore ~/ unitsPerBox` si &gt; 0, si no 0.
/// - [purchaseLineTotalCop] — `L`, suma COP de las líneas agregadas para ese producto en el ticket.
/// - [purchaseUnits] — `U`, suma de unidades que entran (`unitsToDeduct` agregados).
///
/// Lanza [ArgumentError] si [purchaseUnits] ≤ 0.
int weightedUnitCostCop({
  required int stockUnitsBefore,
  required int costPerBoxCOPBefore,
  required int purchaseLineTotalCop,
  required int purchaseUnits,
  int unitsPerBox = 24,
}) {
  if (purchaseUnits <= 0) {
    throw ArgumentError.value(
      purchaseUnits,
      'purchaseUnits',
      'must be positive',
    );
  }
  final upb = ProductModel.normalizeStoredUnitsPerBox(unitsPerBox);
  final cu = costPerBoxCOPBefore > 0 ? costPerBoxCOPBefore ~/ upb : 0;
  final numerator = stockUnitsBefore * cu + purchaseLineTotalCop;
  final denom = stockUnitsBefore + purchaseUnits;
  return (numerator + denom ~/ 2) ~/ denom;
}

/// Deriva [ProductModel.costPerBoxCOP] desde un costo unitario ya promediado: `unitCost × unitsPerBox`.
///
/// Mantiene coherencia con [ProductModel.costPerUnitFromBox].
int costPerBoxCOPFromUnitCostCop(int unitCostCop, {int unitsPerBox = 24}) {
  final upb = ProductModel.normalizeStoredUnitsPerBox(unitsPerBox);
  return unitCostCop * upb;
}

/// Construye el mapa `prices` para las seis celdas (presentación × temperatura) usando
/// [ProductModel.suggestedPriceForPresentation] con [newCostPerBoxCOP] y los % ya guardados en [base].
///
/// Preserva claves adicionales en [base.prices] que no sean de la matriz estándar.
Map<String, int> buildSuggestedPricesMap(
  ProductModel base,
  int newCostPerBoxCOP,
) {
  final withCost = base.copyWith(costPerBoxCOP: newCostPerBoxCOP);
  final out = Map<String, int>.from(base.prices);
  for (final p in UnitType.values) {
    out['${p.value}_${Temperature.ambient.value}'] =
        withCost.suggestedPriceForPresentation(p, cold: false);
    out['${p.value}_${Temperature.cold.value}'] =
        withCost.suggestedPriceForPresentation(p, cold: true);
  }
  return out;
}

/// Resultado del **disparador B** (roadmap): el costo por caja derivado del promedio
/// redondeado difiere del guardado → se persiste al menos [newCostPerBoxCOP].
///
/// [newPricesMap] es no nulo solo si además aplican [applyRetailPricesFromWeightedCost]
/// y el umbral [minCostPerBoxDeltaCopForRetailPrices] (fase C) en
/// [maybeWeightedPricingAfterPurchase].
class WeightedPurchasePricingOutcome {
  /// Crea el resultado: [newPricesMap] `null` = solo actualizar costo por caja en Firestore.
  const WeightedPurchasePricingOutcome({
    required this.newCostPerBoxCOP,
    this.newPricesMap,
  });

  /// Nuevo `costPerBoxCOP` (costo unitario promediado × unidades por caja del producto).
  final int newCostPerBoxCOP;

  /// Mapa completo `prices` si hubo recálculo de venta; `null` si solo costo (umbral o toggle).
  final Map<String, int>? newPricesMap;
}

/// Si el promedio ponderado implica un `costPerBoxCOP` distinto al actual, devuelve
/// [WeightedPurchasePricingOutcome]; si no, `null` (solo sube stock).
///
/// [applyRetailPricesFromWeightedCost]: si es `false`, [WeightedPurchasePricingOutcome.newPricesMap]
/// queda `null` (solo se persiste costo; precios de venta intactos).
///
/// [minCostPerBoxDeltaCopForRetailPrices]: si &gt; 0 y `|nuevo caja − viejo caja|` es menor,
/// se persiste el nuevo costo pero **no** el mapa `prices`. Con `0` no se aplica este filtro.
///
/// [productFromDoc] debe reflejar el snapshot **antes** de aplicar el incremento de stock
/// de esta compra (mismo [ProductModel.stockUnits] que `S` en la fórmula).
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

  final upb = productFromDoc.effectiveUnitsPerBox;
  final unit = weightedUnitCostCop(
    stockUnitsBefore: stockUnitsBefore,
    costPerBoxCOPBefore: productFromDoc.costPerBoxCOP,
    purchaseLineTotalCop: purchaseTotalLineCostCop,
    purchaseUnits: purchaseTotalUnits,
    unitsPerBox: upb,
  );
  final newBox = costPerBoxCOPFromUnitCostCop(unit, unitsPerBox: upb);
  if (newBox == productFromDoc.costPerBoxCOP) return null;

  Map<String, int>? pricesMap;
  if (applyRetailPricesFromWeightedCost) {
    final delta = (newBox - productFromDoc.costPerBoxCOP).abs();
    if (minCostPerBoxDeltaCopForRetailPrices <= 0 ||
        delta >= minCostPerBoxDeltaCopForRetailPrices) {
      pricesMap = buildSuggestedPricesMap(productFromDoc, newBox);
    }
  }

  return WeightedPurchasePricingOutcome(
    newCostPerBoxCOP: newBox,
    newPricesMap: pricesMap,
  );
}
