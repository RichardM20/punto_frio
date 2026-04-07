import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Lista de pantallas principales
    final List<Widget> screens = [
      const InventoryPage(),
      const SalesPage(),
      const Center(child: Text('Pantalla de Deudas (Próximamente)')),
    ];

    return Scaffold(
      // Usamos LayoutBuilder para saber si es Web o Móvil
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            // DISEÑO PARA WEB (Menú Lateral)
            return Row(
              children: [
                Obx(
                  () => NavigationRail(
                    backgroundColor: Colors.indigo,
                    selectedIndex: controller.currentIndex.value,
                    onDestinationSelected: controller.changeIndex,
                    unselectedIconTheme: const IconThemeData(
                      color: Colors.white54,
                    ),
                    selectedIconTheme: const IconThemeData(color: Colors.white),
                    unselectedLabelTextStyle: const TextStyle(
                      color: Colors.white54,
                    ),
                    selectedLabelTextStyle: const TextStyle(
                      color: Colors.white,
                    ),
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.inventory),
                        label: Text('Inventario'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.point_of_sale),
                        label: Text('Ventas'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.people),
                        label: Text('Deudas'),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: Obx(() => screens[controller.currentIndex.value]),
                ),
              ],
            );
          } else {
            // DISEÑO PARA MÓVIL (Pantalla completa + Barra inferior)
            return Obx(() => screens[controller.currentIndex.value]);
          }
        },
      ),
      // Barra inferior solo visible en móviles
      bottomNavigationBar: context.width <= 600
          ? Obx(
              () => BottomNavigationBar(
                backgroundColor: Colors.indigo,
                selectedIconTheme: IconThemeData(color: Colors.white),
                unselectedIconTheme: IconThemeData(color: Colors.white54),
                unselectedItemColor: Colors.white70,
                selectedItemColor: Colors.white,
                currentIndex: controller.currentIndex.value,
                onTap: controller.changeIndex,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.inventory),
                    label: 'Inventario',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.point_of_sale),
                    label: 'Ventas',
                  ),

                  BottomNavigationBarItem(
                    icon: Icon(Icons.people),
                    label: 'Deudas',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
