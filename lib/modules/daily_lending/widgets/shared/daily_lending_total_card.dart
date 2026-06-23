import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tarjeta KPI «Total por cobrar» en listado de cobra diarios.
class DailyLendingTotalCard extends StatelessWidget {
  const DailyLendingTotalCard({super.key, required this.totalCop});

  final int totalCop;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppDesignColors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.savings_outlined, color: AppDesignColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total por cobrar',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                  Text(
                    totalCop.toCOP,
                    style: AppDesignTextStyles.boldInter20(
                      AppDesignColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
