import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import '../controllers/balance_transfer_history_controller.dart';
import '../widgets/transfer_card.dart';

/// Historial de transferencias de saldo registradas en `balance_transfers`.
class BalanceTransferHistoryPage extends GetView<BalanceTransferHistoryController> {
  const BalanceTransferHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de transferencias')),
      body: ResponsivePageWidth(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutService.historyListMaxWidth,
            ),
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.transfers.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.loadTransfers,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('Aun no hay transferencias registradas.')),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadTransfers,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
                  itemCount: controller.transfers.length,
                  itemBuilder: (context, index) {
                    final transfer = controller.transfers[index];
                    return TransferCard(transfer: transfer);
                  },
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
