import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_line_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_snapshot.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_models.dart';
import 'package:punto_frio_donde_angel/data/services/inventory_period/inventory_period_math.dart';

/// Ensambla líneas y snapshot de arqueo (sin I/O).
class InventoryPeriodComposer {
  InventoryPeriodComposer._();

  /// Calcula líneas para todos los productos relevantes del cierre.
  static List<InventoryPeriodLineModel> composeLines({
    required Map<String, int> openingUnitsByProductId,
    required Map<String, int> closingUnitsByProductId,
    required Map<String, int> purchasedUnitsByProductId,
    required Map<String, ProductModel> productsById,
  }) {
    final productIds = <String>{
      ...openingUnitsByProductId.keys,
      ...closingUnitsByProductId.keys,
      ...purchasedUnitsByProductId.keys,
    };

    final lines = <InventoryPeriodLineModel>[];
    for (final productId in productIds) {
      final product = productsById[productId];
      final name = product?.name.trim().isNotEmpty == true
          ? product!.name.trim()
          : 'Producto';
      final opening = openingUnitsByProductId[productId] ?? 0;
      final closing = closingUnitsByProductId[productId] ?? 0;
      final purchased = purchasedUnitsByProductId[productId] ?? 0;
      final computed = computeInventoryPeriodLine(
        productId: productId,
        productName: name,
        openingUnits: opening,
        purchasedUnits: purchased,
        closingUnits: closing,
        product: product,
      );
      lines.add(
        InventoryPeriodLineModel(
          productId: computed.productId,
          productName: computed.productName,
          openingUnits: computed.openingUnits,
          closingUnits: computed.closingUnits,
          purchasedUnits: computed.purchasedUnits,
          inferredSoldUnits: computed.inferredSoldUnits,
          referenceSalePricePerUnitCop: computed.referenceSalePricePerUnitCop,
          referenceCostPerUnitCop: computed.referenceCostPerUnitCop,
          inferredRevenueCop: computed.inferredRevenueCop,
          inferredCmvCop: computed.inferredCmvCop,
          inferredMarginCop: computed.inferredMarginCop,
          hasCountAnomaly: computed.hasCountAnomaly,
          missingSalePrice: computed.missingSalePrice,
        ),
      );
    }

    lines.sort((a, b) => a.productName.compareTo(b.productName));
    return lines;
  }

  /// Arma [InventoryPeriodSnapshot] con cabecera enriquecida y líneas.
  static InventoryPeriodSnapshot composeSnapshot({
    required InventoryPeriodModel periodHeader,
    required List<InventoryPeriodLineModel> lines,
  }) {
    return InventoryPeriodSnapshot(period: periodHeader, lines: lines);
  }

  /// Suma costo total de compras del rango.
  static int purchasesTotalCostCop(Iterable<PurchaseModel> purchases) =>
      purchases.fold<int>(0, (s, p) => s + p.totalCost);

  /// Une detalles de compras en mapa por producto.
  static Map<String, int> purchasedUnitsFromDetails(
    Iterable<PurchaseDetailModel> details,
  ) => aggregatePurchasedUnitsByProduct(details);
}
