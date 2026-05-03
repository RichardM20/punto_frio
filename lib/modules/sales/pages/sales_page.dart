import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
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
            onPressed: () =>
                Get.to(() => const HistoryPage()), // Lo abres como una pantalla aparte
          ),
        ],
      ),

      body: ResponsivePageWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              BuildSelectedTemp(),
              BuildTypeSelector(),
              ListProducts(),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BuildTotalBottonBar(),
    );
  }
}
