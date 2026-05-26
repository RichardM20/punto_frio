import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Pantalla de surtido: lista/grid de productos y barra de revisión de compra.
class PurchasePage extends GetView<PurchaseController> {
  const PurchasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text('Registrar Compra'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de compras',
            onPressed: () => Get.to(() => const PurchaseHistoryPage()),
          ),
        ],
      ),
      body: ResponsivePageWidth(child: PurchaseProductList()),
      bottomNavigationBar: const PurchaseReviewSummaryBar(),
    );
  }
}
