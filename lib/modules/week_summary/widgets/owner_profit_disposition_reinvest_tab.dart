import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/controllers/owner_profit_disposition_history_controller.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_disposition_empty_history_placeholder.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_reinvest_card.dart';

/// Pestaña de reinversiones en el historial de disposiciones del dueño.
class OwnerProfitDispositionReinvestTab
    extends GetView<OwnerProfitDispositionHistoryController> {
  const OwnerProfitDispositionReinvestTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.reinvestDecisions.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.loadHistory,
          child: const OwnerProfitDispositionEmptyHistoryPlaceholder(
            icon: Icons.trending_up_outlined,
            title: 'Sin reinversiones registradas',
            message:
                'Las decisiones de reinvertir ganancia del dueño quedarán listadas aquí por mes calendario.',
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: controller.loadHistory,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          itemCount: controller.reinvestDecisions.length,
          itemBuilder: (context, index) {
            return OwnerProfitReinvestCard(
              record: controller.reinvestDecisions[index],
            );
          },
        ),
      );
    });
  }
}
