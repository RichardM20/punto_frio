import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Resumen del valor total del inventario (costo × stock) en la pantalla de productos.
class ProductsInventoryValueBanner extends StatelessWidget {
  const ProductsInventoryValueBanner({
    super.key,
    required this.totalCop,
    required this.exportingPdf,
    required this.onExportCatalog,
  });

  final int totalCop;
  final bool exportingPdf;
  final VoidCallback? onExportCatalog;
  @override
  Widget build(BuildContext context) {
    final exportLabel = !kIsWeb ? 'Compartir catálogo' : 'Descargar catálogo';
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

            OutlinedPrimaryButton(
              height: 40,
              width: 140,
              label: exportLabel,
              icon: kIsWeb
                  ? Icons.download_outlined
                  : Icons.picture_as_pdf_outlined,
              isLoading: exportingPdf,
              onPressed: onExportCatalog,
            ),
          ],
        ),
      ),
    );
  }
}
