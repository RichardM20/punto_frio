import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const InventoryPage(),
      const ProductsPage(),
      const SalesPage(),
      const PurchasePage(),
    ];

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Row(
              children: [
                Obx(
                  () => HomeNavigationRail(
                    selectedIndex: controller.currentIndex.value,
                    onDestinationSelected: controller.changeIndex,
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: Obx(() => screens[controller.currentIndex.value]),
                ),
              ],
            );
          }
          return Obx(() => screens[controller.currentIndex.value]);
        },
      ),
      bottomNavigationBar: context.width <= 600
          ? Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoggedUserIndicator.mobileBar(),

                  HomeBottomNavigationBar(
                    currentIndex: controller.currentIndex.value,
                    onTap: controller.changeIndex,
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
