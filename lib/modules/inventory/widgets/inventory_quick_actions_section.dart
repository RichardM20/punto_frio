import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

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

/// Título de sección + fila horizontal de [InventoryQuickActionsSection].
///
/// No ocupa espacio si [actions] está vacía.
class InventoryQuickActionsGroup extends StatelessWidget {
  const InventoryQuickActionsGroup({
    super.key,
    required this.title,
    required this.actions,
  });

  final String title;
  final List<InventoryQuickActionItem> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
          child: Text(
            title,
            style: AppDesignTextStyles.semiboldInter16(
              AppDesignColors.onSurfaceStrong,
            ),
          ),
        ),
        InventoryQuickActionsSection(actions: actions),
      ],
    );
  }
}

/// Sección responsive de acciones rápidas pensada para móvil y web.
class InventoryQuickActionsSection extends StatelessWidget {
  const InventoryQuickActionsSection({super.key, required this.actions});

  final List<InventoryQuickActionItem> actions;

  @override
  Widget build(BuildContext context) {
    final isWebWide = MediaQuery.of(context).size.width >= 700;
    final tileSize = isWebWide ? 130.0 : 70.0;
    final tileWidth = PlatformLayout.isDesktopLayout && isWebWide
        ? 140.0
        : 80.0;
    final tileHeight = PlatformLayout.isDesktopLayout && isWebWide
        ? 170.0
        : 130.0;
    return SizedBox(
      height: tileHeight,
      child: Scrollbar(
        child: ListView.separated(
          padding: const EdgeInsets.only(left: 12, right: 12, bottom: 10),
          separatorBuilder: (context, index) => const SizedBox(width: 4),
          scrollDirection: Axis.horizontal,
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final item = actions[index];
            return SizedBox(
              width: tileWidth,
              child: InventoryQuickActionTile(
                label: item.label,
                icon: item.icon,
                onTap: item.onTap,
                minTileSize: tileSize,
              ),
            );
          },
        ),
      ),
    );
  }
}
