import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_models.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sales_quarter_extract_data.dart';
import 'package:punto_frio_donde_angel/data/services/week_summary/week_summary_math.dart';

/// Compone el DTO del extracto trimestral de ventas solo con cabeceras de venta.
SalesQuarterExtractData composeSalesQuarterExtractData({
  required QuarterPeriod quarter,
  required DateTime generatedAt,
  required String businessDisplayName,
  required List<SaleModel> sales,
}) {
  final transactionRows = sales
      .map(
        (sale) => SalesQuarterExtractTransactionRow(
          soldAt: sale.date,
          description: _saleDescriptionDisplay(sale),
          itemsCount: sale.itemsCount,
          totalCop: sale.totalFinal,
        ),
      )
      .toList()
    ..sort((a, b) => b.soldAt.compareTo(a.soldAt));

  return SalesQuarterExtractData(
    quarter: quarter,
    generatedAt: generatedAt,
    businessDisplayName: businessDisplayName,
    totalVentasCop: totalVentasCopFromSales(sales),
    transactionCount: sales.length,
    transactionRows: transactionRows,
  );
}

String _saleDescriptionDisplay(SaleModel sale) {
  final description = sale.description.trim();
  if (description.isNotEmpty) return description;
  final userName = sale.userName.trim();
  if (userName.isNotEmpty) return userName;
  return 'Venta';
}
