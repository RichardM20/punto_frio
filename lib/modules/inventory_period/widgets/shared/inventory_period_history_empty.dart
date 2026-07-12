import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Estado vacío del historial de arqueos.
class InventoryPeriodHistoryEmpty extends StatelessWidget {
  const InventoryPeriodHistoryEmpty({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 8 : 24),
      child: Column(
        children: [
          Icon(
            Icons.history_rounded,
            size: 36,
            color: AppDesignColors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Sin arqueos cerrados',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Al cerrar un arqueo aparecerá aquí el resumen.',
            textAlign: TextAlign.center,
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
