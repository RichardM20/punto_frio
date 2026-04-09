import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class HistoryPage extends GetView<HistoryController> {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cierre de Caja Hoy')),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),

          child: Column(
            children: [
              _buildDailySummary(),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.sales.isEmpty) {
                    return const Center(child: Text('Sin ventas hoy'));
                  }

                  return ListView.builder(
                    itemCount: controller.sales.length,
                    itemBuilder: (context, index) =>
                        _buildSaleCard(controller.sales[index]),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailySummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Text(
            'VENTAS TOTALES HOY',
            style: TextStyle(color: Colors.white70),
          ),
          Obx(
            () => Text(
              controller.dailyTotal.toCOP,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleCard(SaleModel sale) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        onTap: () {
          controller.loadDetails(sale.id);

          _showSaleDetails(sale);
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
            if (sale.financialAccountName.isNotEmpty)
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

  void _showSaleDetails(SaleModel sale) async {
    // Cargamos los detalles desde la sub-colección

    Get.bottomSheet(DetailSaleModal(controller: controller));
  }
}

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
            Text(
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
