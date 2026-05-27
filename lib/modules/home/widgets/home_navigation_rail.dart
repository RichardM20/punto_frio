import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import 'home_nav_destinations.dart';

/// Menú lateral (ancho > 600) del home: [NavigationRail] con estilo índigo.
class HomeNavigationRail extends StatelessWidget {
  const HomeNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      backgroundColor: AppDesignColors.primary,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      unselectedIconTheme: IconThemeData(
        color: AppDesignColors.onSurfaceVariantLight,
      ),
      selectedIconTheme: IconThemeData(color: AppDesignColors.primary),
      unselectedLabelTextStyle: TextStyle(
        color: AppDesignColors.onSurfaceVariantLight,
      ),
      selectedLabelTextStyle: TextStyle(
        color: AppDesignColors.surface,
        fontWeight: FontWeight.bold,
      ),
      labelType: NavigationRailLabelType.all,
      destinations: [
        for (final d in kHomeNavDestinations)
          NavigationRailDestination(icon: Icon(d.icon), label: Text(d.label)),
      ],
      trailing: Padding(
        padding: const EdgeInsets.all(8.0),
        child: const LoggedUserIndicator.rail(),
      ),

      trailingAtBottom: true,
    );
  }
}
