import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/export_cash_shift_report_pdf.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/open_cash_shift_report_preview.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_loading_dialog.dart';

void openSheetShiftClosedMobile({required CashShiftReportData report}) {
  openCashShiftSheet(SheetShiftClosedMobile(report: report));
}

class SheetShiftClosedMobile extends StatelessWidget {
  const SheetShiftClosedMobile({super.key, required this.report});

  final CashShiftReportData report;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final variance = report.totalVarianceCop;
    final varianceColor = variance == 0
        ? AppDesignColors.onSurface
        : variance > 0
        ? AppDesignColors.onWarning
        : AppDesignColors.error;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Cierre de caja',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppDesignColors.successSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                color: AppDesignColors.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'El proceso de cierre se ha completado correctamente.',
              style: AppDesignTextStyles.regularInter16(
                AppDesignColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppDesignColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppDesignColors.divider),
              ),
              child: Column(
                children: [
                  _buildSummaryRow(
                    'Cierre',
                    report.closedAt != null
                        ? formatShortDateTime(report.closedAt!)
                        : '-',
                  ),
                  const Divider(height: 16),
                  _buildSummaryRow(
                    'Diferencia total',
                    variance.toCOP,
                    valueColor: varianceColor,
                  ),
                  if (report.notes != null && report.notes!.trim().isNotEmpty) ...[
                    const Divider(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOTAS DEL CAJERO',
                          style: AppDesignTextStyles.semiboldInter11(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppDesignColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            report.notes!.trim(),
                            style: AppDesignTextStyles.regularInter14(
                              AppDesignColors.onSurfaceVariant,
                            ).copyWith(fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppDesignColors.errorSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppDesignColors.error.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.block,
                    color: AppDesignColors.error,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'El sistema ha sido bloqueado para nuevas ventas.',
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Exportar Reporte (PDF)',
              icon: Icons.picture_as_pdf,
              onPressed: () => exportCashShiftReportPdf(report),
              height: 48,
            ),
            const SizedBox(height: 12),
            OutlinedPrimaryButton(
              label: 'Ver resumen',
              icon: Icons.summarize_outlined,
              onPressed: () => openCashShiftReportPreview(report),
              height: 48,
            ),
            const SizedBox(height: 12),
            OutlinedPrimaryButton(
              label: 'Ver historial de arqueos',
              icon: Icons.history,
              onPressed: openCashShiftArqueoHistoryFlow,
              height: 48,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: AppDesignTextStyles.boldInter14(
            valueColor ?? AppDesignColors.onSurface,
          ),
        ),
      ],
    );
  }
}
