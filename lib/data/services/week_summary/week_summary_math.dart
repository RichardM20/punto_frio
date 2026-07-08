import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';

/// Constantes de reparto sugerido (margen neto repartible).
const int kWeekSummaryOwnerSharePercent = 25;
const int kWeekSummaryReinversionSharePercent = 75;

/// Porcentaje **entero** `value / sales * 100` (truncación hacia cero).
///
/// Retorna `null` si [salesTotalCop] ≤ 0 (UI: «—» / N/A).
int? ratioPercentOverSales(int salesTotalCop, int valueCop) {
  if (salesTotalCop <= 0) return null;
  return (valueCop * 100) ~/ salesTotalCop;
}

/// Porcentaje del monto respecto a [baseRepartoCop] (margen neto repartible).
///
/// Retorna `null` si [baseRepartoCop] ≤ 0.
int? ratioPercentOfRepartoBase(int baseRepartoCop, int valueCop) {
  if (baseRepartoCop <= 0) return null;
  return (valueCop * 100) ~/ baseRepartoCop;
}

/// `base = max(0, margenNeto)`; luego [kWeekSummaryOwnerSharePercent] % dueño (entero) y el resto a inversión.
({int gananciaDuenoCop, int inversionSugeridaCop})
repartoSugeridoFromMargenNeto(int margenNetoCop) {
  final base = margenNetoCop < 0 ? 0 : margenNetoCop;
  final ganancia = (base * kWeekSummaryOwnerSharePercent) ~/ 100;
  final inversion = base - ganancia;
  return (gananciaDuenoCop: ganancia, inversionSugeridaCop: inversion);
}

/// CMV del periodo: costo guardado en cabeceras de venta + fallback legacy por detalle.
///
/// Ventas con [SaleModel.totalCostCop] no null usan el valor persistido al registrar.
/// Las demás usan [computeCmvCopFromSaleDetails] con catálogo actual.
int totalCmvCopForPeriod({
  required List<SaleModel> sales,
  required List<SaleDetailModel> legacySaleDetails,
  required Map<String, ProductModel> productsById,
}) {
  var sum = 0;
  for (final sale in sales) {
    if (sale.totalCostCop != null) {
      sum += sale.totalCostCop!;
    }
  }
  if (legacySaleDetails.isNotEmpty) {
    sum += computeCmvCopFromSaleDetails(legacySaleDetails, productsById);
  }
  return sum;
}

/// CMV legacy: suma `units_deducted × costo_unitario` con [ProductModel.costPerUnitFromBox].
///
/// Costo **según producto actual** en catálogo (no histórico al momento de la venta).
/// Líneas cuyo [SaleDetailModel.productId] no está en [productsById] se omiten (costo 0).
int computeCmvCopFromSaleDetails(
  Iterable<SaleDetailModel> details,
  Map<String, ProductModel> productsById,
) {
  var sum = 0;
  for (final d in details) {
    final p = productsById[d.productId];
    if (p == null) continue;
    sum += d.unitsDeducted * p.costPerUnitFromBox;
  }
  return sum;
}

/// Suma [SaleModel.totalFinal] (alineado al banner de historial de ventas).
int totalVentasCopFromSales(Iterable<SaleModel> sales) =>
    sales.fold<int>(0, (s, e) => s + e.totalFinal);
