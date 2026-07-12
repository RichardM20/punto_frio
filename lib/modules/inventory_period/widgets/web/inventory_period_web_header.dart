import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Cabecera interior de la vista web del arqueo de inventario.
class InventoryPeriodWebHeader extends StatelessWidget {
  const InventoryPeriodWebHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          'CONTROL DE INVENTARIO',
          style: AppDesignTextStyles.semiboldInter12(
            AppDesignColors.onSurfaceMuted,
          ),
        ),
        Text(
          'Arqueo de inventario',
          style: AppDesignTextStyles.extraBoldManrope28(
            AppDesignColors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Registra el conteo inicial, opera con compras normales y al cerrar '
          'compara el stock físico para estimar ventas y utilidad del periodo.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
