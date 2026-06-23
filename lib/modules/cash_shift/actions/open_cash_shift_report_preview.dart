import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift.dart';

/// Cierra diálogos GetX abiertos encima de la ruta actual (p. ej. reporte Z).
void dismissCashShiftOverlays() {
  while (Get.isDialogOpen == true) {
    Get.back<void>();
  }
}

/// Abre el preview del Reporte Z con layout distinto por plataforma (Stitch 12).
void openCashShiftReportPreview(CashShiftReportData report) {
  if (kIsWeb) {
    Get.dialog<void>(
      Builder(
        builder: (dialogContext) {
          return PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              Navigator.of(dialogContext).pop();
            },
            child: Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 720,
                  maxHeight: 820,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Material(
                    color: AppDesignColors.surface,
                    child: ReporteZPreviewWeb(
                      report: report,
                      onClose: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      barrierDismissible: true,
    );
    return;
  }

  final maxH = Get.height * 0.9;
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
