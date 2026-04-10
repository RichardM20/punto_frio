import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/history_sales_controller.dart';

/// Bottom sheet con líneas de detalle de una venta del historial.
class DetailSaleModal extends StatelessWidget {
  const DetailSaleModal({super.key, required this.controller});

  final HistoryController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Detalle de Venta',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const Divider(),
            Obx(() {
              return Column(
                children: [
                  ...controller.details.map(
                    (d) => ListTile(
                      title: Text(d.productName),
                      subtitle: Text('${d.unitType} - ${d.temperature}'),
                      trailing: Text(d.subtotal.toCOP),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
