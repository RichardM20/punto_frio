import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/purchase/purchase.dart';
import 'package:intl/intl.dart';

class PurchaseCard extends GetView<PurchaseHistoryController> {
  const PurchaseCard({super.key, required this.purchase, required this.sheetMaxHeight});
  final PurchaseModel purchase;
  final double sheetMaxHeight;

  Future<void> _openDetail(
    BuildContext context,
    PurchaseModel purchase,
    double sheetMaxHeight,
  ) async {
    await controller.loadDetails(purchase);
    if (!context.mounted) return;

    Get.bottomSheet<void>(
      PurchaseDetailSheet(purchase: purchase, maxHeight: sheetMaxHeight),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: () => _openDetail(context, purchase, sheetMaxHeight),
        title: Text(
          purchase.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(DateFormat('dd/MM/yyyy · hh:mm a').format(purchase.date)),
            if (purchase.hasAnomalousPaymentSplits)
              Text(
                'Varios tramos de pago',
                style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
              )
            else if (purchase.paymentSplits.length > 1)
              Text(
                'Mixto · ${purchase.paymentSplits.map((s) => s.amountCop.toCOP).join(' · ')}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              )
            else if (purchase.defersPaymentSplitDetail)
              Text(
                'Pago mixto · ver detalle',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              )
            else if (purchase.financialAccountName.isNotEmpty)
              Text(
                '${purchase.paymentMethodLabel.isNotEmpty ? purchase.paymentMethodLabel : purchase.paymentMethod} · ${purchase.financialAccountName}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
          ],
        ),
        trailing: Text(
          purchase.totalCost.toCOP,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}