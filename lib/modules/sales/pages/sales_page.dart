import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_confirm_bar_entrance.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_page_content_transition.dart';

class SalesPage extends GetView<SalesController> {
  const SalesPage({super.key});

  static const _contentSwitchDuration = Duration(milliseconds: 600);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesignColors.background,
      appBar: AppBar(
        title: const Text('Registrar Venta'),
        backgroundColor: AppDesignColors.primary,
        foregroundColor: AppDesignColors.onPrimary,
        iconTheme: const IconThemeData(color: AppDesignColors.onPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial de ventas',
            onPressed: () => Get.to(() => const HistoryPage()),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ResponsivePageWidth(
          widePadding: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SalesProductLookupField(),
              Expanded(
                child: Obx(() {
                  final hasItems = controller.cart.isNotEmpty;
                  return AnimatedSwitcher(
                    duration: _contentSwitchDuration,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: salesPageContentTransition,
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: [...previousChildren, ?currentChild],
                      );
                    },
                    child: hasItems
                        ? CustomScrollView(
                            key: const ValueKey('sales-cart-scroll'),
                            physics: const ClampingScrollPhysics(),
                            slivers: const [
                              SliverToBoxAdapter(child: SizedBox(height: 4)),
                              SalesCartSection(),
                              SalesCheckoutSection(),
                              SliverToBoxAdapter(child: SizedBox(height: 20)),
                            ],
                          )
                        : const SalesEmptyCartPrompt(
                            key: ValueKey('sales-empty-prompt'),
                          ),
                  );
                }),
              ),
              Obx(() {
                if (!controller.cart.isNotEmpty) {
                  return const SizedBox.shrink();
                }
                return const SalesConfirmBarEntrance(
                  key: ValueKey('sales-confirm-bar'),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
