import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import 'home_nav_destinations.dart';

/// Barra inferior del home (móvil): [BottomNavigationBar] con estilo índigo.
///
/// [type] fijo para que con 4+ ítems no cambie a modo shifting (fondos blancos).
class HomeBottomNavigationBar extends StatelessWidget {
  const HomeBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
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
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        for (final d in kHomeNavDestinations)
          BottomNavigationBarItem(icon: Icon(d.icon), label: d.label),
      ],
    );
  }
}
