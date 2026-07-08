import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_models.dart';
import 'package:punto_frio_donde_angel/data/models/purchase/purchase_quarter_extract_data.dart';

String _purchasePresentationKey(PurchaseDetailModel detail) =>
    detail.presentationLabel;

/// Agrega líneas de compra por producto + presentación.
PurchaseQuarterExtractData composePurchaseQuarterExtractData({
  required QuarterPeriod quarter,
  required DateTime generatedAt,
  required String businessDisplayName,
  required List<PurchaseModel> purchases,
  required List<PurchaseDetailModel> allDetails,
}) {
  final totalComprado = purchases.fold<int>(0, (s, p) => s + p.totalCost);

  final transactionRows = purchases
      .map(
        (p) => PurchaseQuarterExtractTransactionRow(
          purchasedAt: p.date,
          supplierName: _purchaseSupplierDisplayName(p),
          itemsCount: p.itemsCount,
          totalCostCop: p.totalCost,
        ),
      )
      .toList()
    ..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));

  final accum = <String, _PurchaseProductAccum>{};

  for (final detail in allDetails) {
    final key = '${detail.productId}::${_purchasePresentationKey(detail)}';
    final existing = accum[key];
    if (existing == null) {
      accum[key] = _PurchaseProductAccum(
        productId: detail.productId,
        productName: detail.productName,
        presentationLabel: _purchasePresentationKey(detail),
        quantity: detail.quantity,
        unitsAdded: detail.unitsAdded,
        costoCop: detail.totalCost,
      );
    } else {
      accum[key] = existing.copyWithAdded(
        quantity: detail.quantity,
        unitsAdded: detail.unitsAdded,
        costoCop: detail.totalCost,
      );
    }
  }

  final rows = accum.values
      .map(
        (e) => PurchaseQuarterExtractProductRow(
          productId: e.productId,
          productName: e.productName,
          presentationLabel: e.presentationLabel,
          quantity: e.quantity,
          unitsAdded: e.unitsAdded,
          costoCop: e.costoCop,
        ),
      )
      .toList()
    ..sort((a, b) => a.productName.toLowerCase().compareTo(b.productName.toLowerCase()));

  return PurchaseQuarterExtractData(
    quarter: quarter,
    generatedAt: generatedAt,
    businessDisplayName: businessDisplayName,
    totalCompradoCop: totalComprado,
    transactionCount: purchases.length,
    transactionRows: transactionRows,
    productRows: rows,
  );
}

String _purchaseSupplierDisplayName(PurchaseModel purchase) {
  final name = purchase.supplierName?.trim() ?? '';
  if (name.isNotEmpty) return name;
  return 'Sin proveedor';
}

class _PurchaseProductAccum {
  const _PurchaseProductAccum({
    required this.productId,
    required this.productName,
    required this.presentationLabel,
    required this.quantity,
    required this.unitsAdded,
    required this.costoCop,
  });

  final String productId;
  final String productName;
  final String presentationLabel;
  final int quantity;
  final int unitsAdded;
  final int costoCop;

  _PurchaseProductAccum copyWithAdded({
    required int quantity,
    required int unitsAdded,
    required int costoCop,
  }) {
    return _PurchaseProductAccum(
      productId: productId,
      productName: productName,
      presentationLabel: presentationLabel,
      quantity: this.quantity + quantity,
      unitsAdded: this.unitsAdded + unitsAdded,
      costoCop: this.costoCop + costoCop,
    );
  }
}
