import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/controllers/owner_profit_disposition_history_controller.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_reinvest_card.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/owner_profit_withdrawal_card.dart';

/// Historial de retiros (Recaudar) y reinversiones del dueño.
///
/// Pestañas implementadas a mano (sin [TabBar] / [TabBarView]) para control total
/// de layout y estilos sobre el fondo del [AppBar].
class OwnerProfitDispositionHistoryPage extends StatefulWidget {
  const OwnerProfitDispositionHistoryPage({super.key});

  static const double tabBarHeight = 52;

  @override
  State<OwnerProfitDispositionHistoryPage> createState() =>
      _OwnerProfitDispositionHistoryPageState();
}

class _OwnerProfitDispositionHistoryPageState
    extends State<OwnerProfitDispositionHistoryPage> {
  int _tabIndex = 0;

  OwnerProfitDispositionHistoryController get _controller => Get.find();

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
            OwnerProfitDispositionHistoryPage.tabBarHeight,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _OwnerDispositionManualTabBar(
                selectedIndex: _tabIndex,
                onChanged: (i) => setState(() => _tabIndex = i),
              ),
              Container(height: 1, color: Colors.white.withValues(alpha: 0.28)),
            ],
          ),
        ),
      ),
      body: ResponsivePageWidth(
        child: Obx(() {
          if (_controller.isLoading.value) {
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
            children: [
              _WithdrawalsTab(controller: _controller),
              _ReinvestTab(controller: _controller),
            ],
          );
        }),
      ),
    );
  }
}

class _OwnerDispositionManualTabBar extends StatelessWidget {
  const _OwnerDispositionManualTabBar({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: OwnerProfitDispositionHistoryPage.tabBarHeight - 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ManualTabButton(
              label: 'Retiros',
              semanticHint: 'Mostrar historial de retiros',
              selected: selectedIndex == 0,
              onTap: () => onChanged(0),
            ),
          ),
          Center(
            child: Container(
              width: 1,
              height: 26,
              color: Colors.white.withValues(alpha: 0.28),
            ),
          ),
          Expanded(
            child: _ManualTabButton(
              label: 'Reinversiones',
              semanticHint: 'Mostrar historial de reinversiones',
              selected: selectedIndex == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualTabButton extends StatelessWidget {
  const _ManualTabButton({
    required this.label,
    required this.semanticHint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticHint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      hint: semanticHint,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white24,
          highlightColor: Colors.white10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? Colors.white : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.2,
                    color: selected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHistoryPlaceholder extends StatelessWidget {
  const _EmptyHistoryPlaceholder({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 52, color: theme.colorScheme.outline),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WithdrawalsTab extends StatelessWidget {
  const _WithdrawalsTab({required this.controller});

  final OwnerProfitDispositionHistoryController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.withdrawals.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.loadHistory,
          child: _EmptyHistoryPlaceholder(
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

class _ReinvestTab extends StatelessWidget {
  const _ReinvestTab({required this.controller});

  final OwnerProfitDispositionHistoryController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.reinvestDecisions.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.loadHistory,
          child: _EmptyHistoryPlaceholder(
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
