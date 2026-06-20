import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/export_cash_shift_report_pdf.dart';

/// Pie del Reporte Z en web (firma + acciones PDF).
class ReportZPreviewWebFooter extends StatelessWidget {
  const ReportZPreviewWebFooter({super.key, required this.report});

  final CashShiftReportData report;

  @override
  Widget build(BuildContext context) {
    final signer = CashShiftReportDisplayUtils.reportUserName(report);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        border: Border(top: BorderSide(color: AppDesignColors.divider)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AppDesignColors.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Firmado digitalmente por $signer',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(
            width: 140,
            child: OutlinedPrimaryButton(
              label: 'Compartir',
              icon: Icons.share_outlined,
              onPressed: () => exportCashShiftReportPdf(report),
              height: 40,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 170,
            child: PrimaryButton(
              label: 'Descargar PDF',
              icon: Icons.download_outlined,
              onPressed: () => exportCashShiftReportPdf(report),
              height: 40,
            ),
          ),
        ],
      ),
    );
  }
}
