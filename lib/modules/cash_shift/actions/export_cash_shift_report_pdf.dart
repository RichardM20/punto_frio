import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/cash_shift_report_file_name.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/cash_shift_report_pdf_builder.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Genera y entrega el PDF del Reporte Z de un turno cerrado.
Future<void> exportCashShiftReportPdf(CashShiftReportData report) async {
  final bytes = await const CashShiftReportPdfBuilder().build(report);
  final fileName = cashShiftReportPdfFileName(
    generatedAt: report.generatedAt,
    shiftId: report.shiftId,
  );
  final business = report.businessDisplayName.trim();
  final shareLabel = business.isEmpty
      ? 'Reporte Z — Cierre de caja'
      : 'Reporte Z — $business';

  await deliverPdfBytes(
    bytes: bytes,
    fileName: fileName,
    shareText: kIsWeb ? null : shareLabel,
  );

  CustomSnackbar.showSuccess(
    title: kIsWeb ? 'PDF descargado' : 'PDF listo',
    message: kIsWeb
        ? 'Revisa la carpeta de descargas de tu navegador.'
        : 'Elige WhatsApp u otra app para enviar el archivo.',
  );
}
