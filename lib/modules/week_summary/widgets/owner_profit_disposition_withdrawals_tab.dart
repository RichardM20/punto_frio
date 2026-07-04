import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/controllers/owner_profit_disposition_history_controller.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_disposition_empty_history_placeholder.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_withdrawal_card.dart';

/// Pestaña de retiros (Recaudar) en el historial de disposiciones del dueño.
class OwnerProfitDispositionWithdrawalsTab
    extends GetView<OwnerProfitDispositionHistoryController> {
  const OwnerProfitDispositionWithdrawalsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.withdrawals.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.loadHistory,
          child: const OwnerProfitDispositionEmptyHistoryPlaceholder(
            icon: Icons.savings_outlined,
            title: 'Sin retiros aún',
            message:
                'Cuando registres un retiro de ganancia del dueño (Recaudar), aparecerá aquí con mes y monto.',
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: controller.loadHistory,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          itemCount: controller.withdrawals.length,
          itemBuilder: (context, index) {
            return OwnerProfitWithdrawalCard(
              record: controller.withdrawals[index],
            );
          },
        ),
      );
    });
  }
}
