import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tarjeta de saldo pendiente del deudor con exportación de estado de cuenta (PDF).
class DebtorPendingBalanceExportCard extends StatelessWidget {
  const DebtorPendingBalanceExportCard({
    super.key,
    required this.pendingAmountCop,
    required this.exportingPdf,
    required this.onExportPdf,
    this.onPayAll,
    this.payingAll = false,
  });

  final int pendingAmountCop;
  final bool exportingPdf;
  final VoidCallback? onExportPdf;
  final VoidCallback? onPayAll;
  final bool payingAll;

  @override
  Widget build(BuildContext context) {
    final showPayAll = pendingAmountCop > 0 && onPayAll != null;

    return Material(
      color: AppDesignColors.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 10,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    const Icon(
                      Icons.person_outline,
                      color: AppDesignColors.primary,
                      size: 26,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saldo pendiente',
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceMuted,
                          ),
                        ),
                        Text(
                          pendingAmountCop.toCOP,
                          style: AppDesignTextStyles.boldInter18(
                            AppDesignColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                OutlinedPrimaryButton(
                  width: 140,
                  height: 40,
                  isLoading: exportingPdf,
                  label: kIsWeb ? 'Descargar PDF' : 'Exportar PDF',
                  icon: kIsWeb
                      ? Icons.download_outlined
                      : Icons.picture_as_pdf_outlined,
                  onPressed: exportingPdf ? null : onExportPdf,
                ),
              ],
            ),
            if (showPayAll)
              PrimaryButton(
                isLoading: payingAll,
                label: 'Pagar todo',
                icon: Icons.payments_outlined,
                color: AppDesignColors.primary,
                onPressed: payingAll ? null : onPayAll,
              ),
          ],
        ),
      ),
    );
  }
}
