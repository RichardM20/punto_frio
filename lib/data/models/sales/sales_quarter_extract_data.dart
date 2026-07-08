import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';

/// Venta individual incluida en el extracto trimestral.
class SalesQuarterExtractTransactionRow {
  const SalesQuarterExtractTransactionRow({
    required this.soldAt,
    required this.description,
    required this.itemsCount,
    required this.totalCop,
  });

  final DateTime soldAt;
  final String description;
  final int itemsCount;
  final int totalCop;
}

/// DTO para PDF de extracto trimestral de ventas.
class SalesQuarterExtractData {
  const SalesQuarterExtractData({
    required this.quarter,
    required this.generatedAt,
    required this.businessDisplayName,
    required this.totalVentasCop,
    required this.transactionCount,
    required this.transactionRows,
  });

  final QuarterPeriod quarter;
  final DateTime generatedAt;
  final String businessDisplayName;
  final int totalVentasCop;
  final int transactionCount;
  final List<SalesQuarterExtractTransactionRow> transactionRows;
}
