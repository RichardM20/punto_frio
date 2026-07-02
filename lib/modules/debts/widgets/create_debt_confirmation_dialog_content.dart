import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Contenido del diálogo de confirmación de deuda.
class CreateDebtConfirmationDialogContent extends StatelessWidget {
  const CreateDebtConfirmationDialogContent({
    super.key,
    required this.debtorName,
    required this.lines,
    required this.stockPreview,
    required this.totalAmountCop,
    required this.totalUnitsToDeduct,
  });

  final String debtorName;
  final List<CreateDebtLineInput> lines;
  final List<ProductStockPreview> stockPreview;
  final int totalAmountCop;
  final int totalUnitsToDeduct;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              debtorName.isEmpty ? 'Deudor sin nombre' : debtorName,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.primary,
              ),
            ),
            const SizedBox(height: 8),

            const SizedBox(height: 14),
            Text(
              'Productos',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            ...lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${line.product.name} - ${createDebtLineSubtitle(line)} · '
                  'x${line.quantity} (${line.unitsToDeduct} u. inv.) · ${line.lineTotalCop.toCOP}',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
              ),
            ),
            const Divider(height: 24),
            Text(
              'Impacto en inventario',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            ...stockPreview.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${item.productName}: ${item.currentStockUnits}u -> ${item.projectedStockUnits}u '
                  '(-${item.unitsToDeduct}u)',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
              ),
            ),
            const Divider(height: 24),
            Text(
              'Total a descontar: $totalUnitsToDeduct unidades',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total por cobrar: ${totalAmountCop.toCOP}',
              style: AppDesignTextStyles.extraBoldInter16(
                AppDesignColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
