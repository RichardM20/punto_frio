import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_models.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_quarter_extract_data.dart';

/// Compone el DTO del extracto trimestral de compras solo con cabeceras de compra.
PurchaseQuarterExtractData composePurchaseQuarterExtractData({
  required QuarterPeriod quarter,
  required DateTime generatedAt,
  required String businessDisplayName,
  required List<PurchaseModel> purchases,
}) {
  final totalComprado = purchases.fold<int>(0, (s, p) => s + p.totalCost);

  final transactionRows = purchases
      .map(
        (p) => PurchaseQuarterExtractTransactionRow(
          purchasedAt: p.date,
          supplierName: _purchaseSupplierDisplayName(p),
          productsDescription: _purchaseProductsDisplay(p),
          itemsCount: p.itemsCount,
          totalCostCop: p.totalCost,
        ),
      )
      .toList()
    ..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));

  return PurchaseQuarterExtractData(
    quarter: quarter,
    generatedAt: generatedAt,
    businessDisplayName: businessDisplayName,
    totalCompradoCop: totalComprado,
    transactionCount: purchases.length,
    transactionRows: transactionRows,
  );
}

String _purchaseSupplierDisplayName(PurchaseModel purchase) {
  final name = purchase.supplierName?.trim() ?? '';
  if (name.isNotEmpty) return name;
  return 'Sin proveedor';
}

String _purchaseProductsDisplay(PurchaseModel purchase) {
  final description = purchase.description.trim();
  if (description.isNotEmpty) return description;
  return 'Sin productos';
}
