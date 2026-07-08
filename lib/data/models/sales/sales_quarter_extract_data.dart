import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';

/// Línea de venta incluida en el extracto trimestral.
class SalesQuarterExtractLineRow {
  const SalesQuarterExtractLineRow({
    required this.soldAt,
    required this.productName,
    required this.presentationLabel,
    required this.quantity,
    required this.subtotalCop,
  });

  final DateTime soldAt;
  final String productName;
  final String presentationLabel;
  final int quantity;
  final int subtotalCop;

  int get unitPriceCop =>
      quantity > 0 ? (subtotalCop / quantity).round() : subtotalCop;
}

/// DTO para PDF de extracto trimestral de ventas.
class SalesQuarterExtractData {
  const SalesQuarterExtractData({
    required this.quarter,
    required this.generatedAt,
    required this.businessDisplayName,
    required this.totalVentasCop,
    required this.transactionCount,
    required this.lineRows,
  });

  final QuarterPeriod quarter;
  final DateTime generatedAt;
  final String businessDisplayName;
  final int totalVentasCop;
  final int transactionCount;
  final List<SalesQuarterExtractLineRow> lineRows;
}
