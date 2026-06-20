import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/export_cash_shift_report_pdf.dart';

/// Pie del Reporte Z en mobile (descargar / compartir PDF).
class ReportZPreviewMobileFooter extends StatelessWidget {
  const ReportZPreviewMobileFooter({super.key, required this.report});

  final CashShiftReportData report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        border: Border(top: BorderSide(color: AppDesignColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: 'Descargar PDF',
              icon: Icons.picture_as_pdf_outlined,
              onPressed: () => exportCashShiftReportPdf(report),
              height: 48,
            ),
            const SizedBox(height: 10),
            OutlinedPrimaryButton(
              label: 'Compartir',
              icon: Icons.share_outlined,
              onPressed: () => exportCashShiftReportPdf(report),
              height: 48,
            ),
          ],
        ),
      ),
    );
  }
}
