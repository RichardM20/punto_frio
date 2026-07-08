import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Muestra el proveedor asociado a una compra en el detalle.
class PurchaseDetailSupplierSection extends StatelessWidget {
  const PurchaseDetailSupplierSection({super.key, required this.purchase});

  final PurchaseModel purchase;

  @override
  Widget build(BuildContext context) {
    final name = purchase.supplierName?.trim();
    final label = (name != null && name.isNotEmpty)
        ? name
        : 'Sin proveedor (registro anterior)';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              Icons.local_shipping_outlined,
              color: AppDesignColors.primary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROVEEDOR',
                    style: AppDesignTextStyles.semiboldInter11(
                      AppDesignColors.onSurfaceVariant,
                    ).copyWith(letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppDesignTextStyles.semiboldInter15(),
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
