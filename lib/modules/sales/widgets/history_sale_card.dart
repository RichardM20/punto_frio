import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/detail_sale_modal.dart';

/// Fila del listado de ventas del día; abre el detalle en bottom sheet.
class HistorySaleCard extends GetView<HistoryController> {
  const HistorySaleCard({super.key, required this.sale});

  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: () async {
          await controller.loadDetails(sale);
          Get.bottomSheet<void>(
            DetailSaleModal(controller: controller, sale: sale),
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
          );
        },
        title: Text(
          sale.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(DateFormat('hh:mm a').format(sale.date)),
            if (sale.discountAmount > 0)
              Text(
                'Desc: -${sale.discountAmount.toCOP}',
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            if (sale.hasAnomalousPaymentSplits)
              Text(
                'Varios tramos de pago',
                style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
              )
            else if (sale.paymentSplits.length > 1)
              Text(
                'Mixto · ${sale.paymentSplits.map((s) => s.amountCop.toCOP).join(' · ')}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              )
            else if (sale.defersPaymentSplitDetail)
              Text(
                'Pago mixto · ver detalle',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              )
            else if (sale.financialAccountName.isNotEmpty)
              Text(
                '${sale.paymentMethodLabel.isNotEmpty ? sale.paymentMethodLabel : sale.paymentMethod} · ${sale.financialAccountName}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
          ],
        ),
        trailing: Text(
          sale.totalFinal.toCOP,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
