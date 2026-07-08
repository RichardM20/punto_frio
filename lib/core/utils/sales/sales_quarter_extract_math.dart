import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_detail_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_quarter_extract_data.dart';
import 'package:punto_frio_donde_angel/data/services/week_summary/week_summary_math.dart';

/// Compone el DTO del extracto trimestral de ventas (sin costos ni márgenes).
SalesQuarterExtractData composeSalesQuarterExtractData({
  required QuarterPeriod quarter,
  required DateTime generatedAt,
  required String businessDisplayName,
  required List<SaleModel> sales,
  required List<List<SaleDetailModel>> detailsBySale,
}) {
  assert(sales.length == detailsBySale.length);

  final lines = <SalesQuarterExtractLineRow>[];

  for (var i = 0; i < sales.length; i++) {
    final sale = sales[i];
    for (final detail in detailsBySale[i]) {
      lines.add(
        SalesQuarterExtractLineRow(
          soldAt: sale.date,
          productName: detail.productName,
          presentationLabel: detail.presentationLabel,
          quantity: detail.quantity,
          subtotalCop: detail.subtotal,
        ),
      );
    }
  }

  lines.sort((a, b) {
    final byDate = a.soldAt.compareTo(b.soldAt);
    if (byDate != 0) return byDate;
    return a.productName.toLowerCase().compareTo(b.productName.toLowerCase());
  });

  return SalesQuarterExtractData(
    quarter: quarter,
    generatedAt: generatedAt,
    businessDisplayName: businessDisplayName,
    totalVentasCop: totalVentasCopFromSales(sales),
    transactionCount: sales.length,
    lineRows: lines,
  );
}
