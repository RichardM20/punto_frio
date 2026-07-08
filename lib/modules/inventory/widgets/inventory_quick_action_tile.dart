import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tarjeta de acción rápida del módulo de inventario.
///
/// Mantiene un layout estable para móvil y web con tamaño mínimo configurable.
class InventoryQuickActionTile extends StatelessWidget {
  const InventoryQuickActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.minTileSize = 120,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final double minTileSize;

  @override
  Widget build(BuildContext context) {
    final isWebWide = MediaQuery.of(context).size.width >= 700;
    final sizeMinTitle = PlatformLayout.isDesktopLayout && isWebWide
        ? 130.0
        : minTileSize;
    final sizeWidthTitle = PlatformLayout.isDesktopLayout && isWebWide
        ? 130.0
        : 110.0;
    final sizeIcon = PlatformLayout.isDesktopLayout && isWebWide ? 50.0 : 30.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            constraints: BoxConstraints(
              minWidth: sizeMinTitle,
              minHeight: sizeMinTitle,
            ),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: AppDesignColors.outlineVariant,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, size: sizeIcon, color: AppDesignColors.primary),
          ),
        ),
        SizedBox(
          width: sizeWidthTitle,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceStrong,
            ),
          ),
        ),
      ],
    );
  }
}
