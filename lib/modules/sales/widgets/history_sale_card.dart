import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sale_description_display.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/detail_sale_modal.dart';

/// Tarjeta de una venta en el historial; abre detalle en bottom sheet.
class HistorySaleCard extends GetView<HistoryController> {
  const HistorySaleCard({super.key, required this.sale});

  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    final lines = parseSaleDescription(sale.description);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await controller.loadDetails(sale);
            Get.bottomSheet<void>(
              DetailSaleModal(controller: controller, sale: sale),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: lines.isEmpty
                          ? Text(
                              sale.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                          : _DescriptionBody(lines: lines),
                    ),
                    Text(
                      sale.totalFinal.toCOP,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatShortDateWithDayNameEs(sale.date),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
                if (sale.discountAmount > 0) ...[
                  Text(
                    'Desc: -${sale.discountAmount.toCOP}',
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
                if (sale.hasAnomalousPaymentSplits) ...[
                  Text(
                    'Varios tramos de pago',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DescriptionBody extends StatelessWidget {
  const _DescriptionBody({required this.lines});

  final List<SaleDescriptionLine> lines;

  @override
  Widget build(BuildContext context) {
    if (lines.length == 1) {
      return _QuantityNameRow(line: lines.first);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: lines
          .map((line) => _QuantityNameRow(line: line, compact: true))
          .toList(),
    );
  }
}

class _QuantityNameRow extends StatelessWidget {
  const _QuantityNameRow({required this.line, this.compact = false});

  final SaleDescriptionLine line;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${saleDescriptionQuantityLabel(line)} ',
            style: const TextStyle(
              color: AppDesignTokens.primary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          TextSpan(
            text: line.name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: compact ? FontWeight.w500 : FontWeight.w500,
              color: AppDesignTokens.onSurface,
            ),
          ),
        ],
      ),
      maxLines: compact ? 1 : 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}
