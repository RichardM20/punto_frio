import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text('Registrar Venta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Get.to(
              () => const HistoryPage(),
            ), // Lo abres como una pantalla aparte
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //Frias o caliente las cervezas.
            BuildSelectedTemp(),
            // Selector de Presentación (Unidad, Six, Caja)
            BuildTypeSelector(),

            // LISTA DE PRODUCTOS
            ListProducts(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(PurchasePage());
        },
        label: const Text('Registrar Compra'),
        icon: const Icon(Icons.add),
      ),
      // BOTÓN FLOTANTE DE TOTAL (Resumen simplificado)
      bottomNavigationBar: BuildTotalBottonBar(),
    );
  }
}
