import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import '../controllers/account_balance_credit_history_controller.dart';
import '../widgets/account_balance_credit_card.dart';

/// Historial de ingresos de saldo (`account_balance_credits`).
class AccountBalanceCreditHistoryPage
    extends GetView<AccountBalanceCreditHistoryController> {
  const AccountBalanceCreditHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de ingresos')),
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
              if (controller.credits.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.loadCredits,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('Aún no hay ingresos registrados.')),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.loadCredits,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
                  itemCount: controller.credits.length,
                  itemBuilder: (context, index) {
                    final record = controller.credits[index];
                    return AccountBalanceCreditCard(record: record);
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
