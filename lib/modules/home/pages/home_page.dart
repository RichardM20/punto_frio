import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  static final List<Widget> _screens = [
    const InventoryPage(),
    const ProductsPage(),
    const SalesPage(),
    const PurchasePage(),
  ];

  int _navIndexForScreen(
    int screenIndex,
    List<HomeNavDestination> destinations,
  ) {
    final idx = destinations.indexWhere((d) => d.screenIndex == screenIndex);
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final caps = AuthorizationService.instance.capabilities;
    final destinations = homeNavDestinationsFor(caps);
    print('context.width: ${context.width}');
    print('context.height: ${context.height}');
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Row(
              children: [
                Obx(
                  () => HomeNavigationRail(
                    destinations: destinations,
                    selectedNavIndex: _navIndexForScreen(
                      controller.currentIndex.value,
                      destinations,
                    ),
                    onDestinationSelected: (navIndex) => controller
                        .changeToScreen(destinations[navIndex].screenIndex),
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: Obx(() => _screens[controller.currentIndex.value]),
                ),
              ],
            );
          }
          return Obx(() => _screens[controller.currentIndex.value]);
        },
      ),
      bottomNavigationBar: context.width <= 600
          ? Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoggedUserIndicator.mobileBar(),
                  HomeBottomNavigationBar(
                    destinations: destinations,
                    currentNavIndex: _navIndexForScreen(
                      controller.currentIndex.value,
                      destinations,
                    ),
                    onTap: (navIndex) => controller.changeToScreen(
                      destinations[navIndex].screenIndex,
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
