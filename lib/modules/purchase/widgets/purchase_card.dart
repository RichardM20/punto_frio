import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_history_controller.dart';

/// Tarjeta de una compra en el historial; abre detalle en pantalla dedicada.
class PurchaseCard extends GetView<PurchaseHistoryController> {
  const PurchaseCard({super.key, required this.purchase});

  final PurchaseModel purchase;

  Future<void> _openDetail() async {
    await controller.loadDetails(purchase);
    Get.toNamed(Routes.PURCHASE_DETAIL, arguments: purchase);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: _openDetail,
        title: Text(
          purchase.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(formatShortDateTime(purchase.date)),
            if (purchase.hasAnomalousPaymentSplits)
              Text(
                'Varios tramos de pago',
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onWarning,
                ),
              ),
          ],
        ),
        trailing: Text(
          purchase.totalCost.toCOP,
          style: AppDesignTextStyles.boldInter14(),
        ),
      ),
    );
  }
}
