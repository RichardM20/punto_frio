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
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        constraints: BoxConstraints(
          minWidth: minTileSize,
          minHeight: minTileSize,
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 4,
          children: [
            Icon(icon, size: 48, color: AppDesignColors.primary),
            SizedBox(
              width: 110,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppDesignTextStyles.regularInter16(
                    AppDesignColors.onSurfaceStrong,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
