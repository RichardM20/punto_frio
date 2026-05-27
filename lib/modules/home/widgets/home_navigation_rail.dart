import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import 'home_nav_destinations.dart';

/// Menú lateral (ancho > 600) del home: [NavigationRail] con estilo índigo.
class HomeNavigationRail extends StatelessWidget {
  const HomeNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedNavIndex,
    required this.onDestinationSelected,
  });

  final List<HomeNavDestination> destinations;
  final int selectedNavIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      backgroundColor: AppDesignColors.primary,
      selectedIndex: selectedNavIndex,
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
        for (final d in destinations)
          NavigationRailDestination(icon: Icon(d.icon), label: Text(d.label)),
      ],
      trailing: const Padding(
        padding: EdgeInsets.all(8),
        child: LoggedUserIndicator.rail(),
      ),
      trailingAtBottom: true,
    );
  }
}
