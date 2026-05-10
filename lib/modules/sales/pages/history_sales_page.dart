import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

class HistoryPage extends GetView<HistoryController> {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cierre de Caja Hoy')),
      body: ResponsivePageWidth(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutService.formColumnMaxWidth,
            ),
            child: const Column(
              spacing: 12,
              children: [
                HistoryDailySummaryBanner(),
                Expanded(child: HistorySalesList()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
