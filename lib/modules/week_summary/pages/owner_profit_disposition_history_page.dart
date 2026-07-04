import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/controllers/owner_profit_disposition_history_controller.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_disposition_manual_tab_bar.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_disposition_reinvest_tab.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_disposition_withdrawals_tab.dart';

/// Historial de retiros (Recaudar) y reinversiones del dueño.
///
/// Pestañas implementadas a mano (sin [TabBar] / [TabBarView]) para control total
/// de layout y estilos sobre el fondo del [AppBar].
class OwnerProfitDispositionHistoryPage extends StatefulWidget {
  const OwnerProfitDispositionHistoryPage({super.key});

  @override
  State<OwnerProfitDispositionHistoryPage> createState() =>
      _OwnerProfitDispositionHistoryPageState();
}

class _OwnerProfitDispositionHistoryPageState
    extends State<OwnerProfitDispositionHistoryPage> {
  int _tabIndex = 0;

  final controller = OwnerProfitDispositionHistoryController.to;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disposiciones del dueño'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: Get.back,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(
            OwnerProfitDispositionManualTabBar.height,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OwnerProfitDispositionManualTabBar(
                selectedIndex: _tabIndex,
                onChanged: (i) => setState(() => _tabIndex = i),
              ),
              Container(
                height: 1,
                color: AppDesignColors.onPrimary.withValues(alpha: 0.28),
              ),
            ],
          ),
        ),
      ),
      body: ResponsivePageWidth(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            );
          }
          return IndexedStack(
            index: _tabIndex,
            sizing: StackFit.expand,
            children: const [
              OwnerProfitDispositionWithdrawalsTab(),
              OwnerProfitDispositionReinvestTab(),
            ],
          );
        }),
      ),
    );
  }
}
