import 'package:flutter/material.dart';

import 'inventory_quick_action_tile.dart';

/// Modelo de acción rápida en inventario.
class InventoryQuickActionItem {
  const InventoryQuickActionItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

/// Sección responsive de acciones rápidas pensada para móvil y web.
class InventoryQuickActionsSection extends StatelessWidget {
  const InventoryQuickActionsSection({super.key, required this.actions});

  final List<InventoryQuickActionItem> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWebWide = constraints.maxWidth >= 700;
        final tileSize = isWebWide ? 170.0 : 110.0;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: actions
              .map(
                (item) => SizedBox(
                  width: tileSize,
                  child: InventoryQuickActionTile(
                    label: item.label,
                    icon: item.icon,
                    onTap: item.onTap,
                    minTileSize: tileSize,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
