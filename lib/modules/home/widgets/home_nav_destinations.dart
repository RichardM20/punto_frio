import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';

/// Definición de un ítem del menú principal del [HomePage].
class HomeNavDestination {
  const HomeNavDestination({
    required this.icon,
    required this.label,
    required this.screenIndex,
  });

  final IconData icon;
  final String label;

  /// Índice en la lista fija de pantallas del shell.
  final int screenIndex;
}

const int kHomeScreenInventory = 0;
const int kHomeScreenProducts = 1;
const int kHomeScreenSales = 2;
const int kHomeScreenPurchases = 3;

/// Todos los destinos del shell (orden de [screenIndex]).
const List<HomeNavDestination> kAllHomeNavDestinations = [
  HomeNavDestination(
    icon: Icons.inventory,
    label: 'Inventario',
    screenIndex: kHomeScreenInventory,
  ),
  HomeNavDestination(
    icon: Icons.grid_view,
    label: 'Productos',
    screenIndex: kHomeScreenProducts,
  ),
  HomeNavDestination(
    icon: Icons.point_of_sale,
    label: 'Ventas',
    screenIndex: kHomeScreenSales,
  ),
  HomeNavDestination(
    icon: Icons.shopping_cart,
    label: 'Compras',
    screenIndex: kHomeScreenPurchases,
  ),
];

/// Destinos visibles según capacidades del rol activo.
List<HomeNavDestination> homeNavDestinationsFor(RoleCapabilities caps) {
  return kAllHomeNavDestinations
      .where(
        (d) =>
            d.screenIndex != kHomeScreenPurchases || caps.canRegisterPurchases,
      )
      .toList();
}
