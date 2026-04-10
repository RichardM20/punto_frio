import 'package:flutter/material.dart';

/// Definición de un ítem del menú principal del [HomePage].
///
/// Se usa tanto en [HomeNavigationRail] como en [HomeBottomNavigationBar].
class HomeNavDestination {
  const HomeNavDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Destinos del shell principal: inventario, ventas, compras, deudas.
const List<HomeNavDestination> kHomeNavDestinations = [
  HomeNavDestination(icon: Icons.inventory, label: 'Inventario'),
  HomeNavDestination(icon: Icons.point_of_sale, label: 'Ventas'),
  HomeNavDestination(icon: Icons.shopping_cart, label: 'Compras'),
  HomeNavDestination(icon: Icons.people, label: 'Deudas'),
];
