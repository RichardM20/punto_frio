import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import 'home_nav_destinations.dart';

/// Barra inferior del home (móvil): [BottomNavigationBar] con estilo índigo.
class HomeBottomNavigationBar extends StatelessWidget {
  const HomeBottomNavigationBar({
    super.key,
    required this.destinations,
    required this.currentNavIndex,
    required this.onTap,
  });

  final List<HomeNavDestination> destinations;
  final int currentNavIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppDesignColors.primary,
      selectedIconTheme: IconThemeData(color: AppDesignColors.surface),
      unselectedIconTheme: IconThemeData(
        color: AppDesignColors.onSurfaceVariantLight,
      ),
      unselectedItemColor: AppDesignColors.onSurfaceVariantLight,
      selectedItemColor: AppDesignColors.surface,
      currentIndex: currentNavIndex,
      onTap: onTap,
      items: [
        for (final d in destinations)
          BottomNavigationBarItem(icon: Icon(d.icon), label: d.label),
      ],
    );
  }
}
