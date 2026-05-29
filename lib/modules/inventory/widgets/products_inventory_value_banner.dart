import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Resumen del valor total del inventario (costo × stock) en la pantalla de productos.
class ProductsInventoryValueBanner extends StatelessWidget {
  const ProductsInventoryValueBanner({super.key, required this.totalCop});

  final int totalCop;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          spacing: 12,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              color: AppDesignColors.primary,
              size: 28,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'Costo total en inventario',
                    style: AppDesignTextStyles.semiboldInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    totalCop.toCOP,
                    style: AppDesignTextStyles.boldInter16(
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
