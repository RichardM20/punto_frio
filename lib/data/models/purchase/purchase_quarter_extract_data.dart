import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';

/// Compra individual incluida en el extracto trimestral.
class PurchaseQuarterExtractTransactionRow {
  const PurchaseQuarterExtractTransactionRow({
    required this.purchasedAt,
    required this.supplierName,
    required this.productsDescription,
    required this.itemsCount,
    required this.totalCostCop,
  });

  final DateTime purchasedAt;
  final String supplierName;
  final String productsDescription;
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
  });

  final QuarterPeriod quarter;
  final DateTime generatedAt;
  final String businessDisplayName;
  final int totalCompradoCop;
  final int transactionCount;
  final List<PurchaseQuarterExtractTransactionRow> transactionRows;
}
