import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';

/// Fila agregada de producto comprado en un trimestre.
class PurchaseQuarterExtractProductRow {
  const PurchaseQuarterExtractProductRow({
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
}

/// Compra individual incluida en el extracto trimestral.
class PurchaseQuarterExtractTransactionRow {
  const PurchaseQuarterExtractTransactionRow({
    required this.purchasedAt,
    required this.supplierName,
    required this.itemsCount,
    required this.totalCostCop,
  });

  final DateTime purchasedAt;
  final String supplierName;
  final int itemsCount;
  final int totalCostCop;
}

/// DTO para PDF de extracto trimestral de compras.
class PurchaseQuarterExtractData {
  const PurchaseQuarterExtractData({
    required this.quarter,
    required this.generatedAt,
    required this.businessDisplayName,
    required this.totalCompradoCop,
    required this.transactionCount,
    required this.transactionRows,
    required this.productRows,
  });

  final QuarterPeriod quarter;
  final DateTime generatedAt;
  final String businessDisplayName;
  final int totalCompradoCop;
  final int transactionCount;
  final List<PurchaseQuarterExtractTransactionRow> transactionRows;
  final List<PurchaseQuarterExtractProductRow> productRows;
}
