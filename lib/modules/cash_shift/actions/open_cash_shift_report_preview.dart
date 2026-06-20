import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift.dart';

/// Abre el preview del Reporte Z con layout distinto por plataforma (Stitch 12).
void openCashShiftReportPreview(CashShiftReportData report) {
  if (kIsWeb) {
    Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 820),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Material(
              color: AppDesignColors.surface,
              child: ReporteZPreviewWeb(report: report),
            ),
          ),
        ),
      ),
      barrierDismissible: true,
    );
    return;
  }

  final maxH = Get.height * 0.94;
  Get.bottomSheet<void>(
    ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SizedBox(
        height: maxH,
        child: ReporteZPreviewMobile(report: report),
      ),
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: false,
  );
}
