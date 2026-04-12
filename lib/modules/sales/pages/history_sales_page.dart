import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';


class HistoryPage extends GetView<HistoryController> {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cierre de Caja Hoy')),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: const Column(
            children: [
              HistoryDailySummaryBanner(),
              Expanded(child: HistorySalesList()),
            ],
          ),
        ),
      ),
    );
  }
}
