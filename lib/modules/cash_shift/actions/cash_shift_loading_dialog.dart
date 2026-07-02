import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Modal de carga bloqueante (p. ej. sobre sheet o diálogo de apertura/cierre).
void showCashShiftBlockingLoadingDialog({
  required String title,
  required String subtitle,
}) {
  showBlockingLoadingDialog(title: title, subtitle: subtitle);
}

/// Cierra el modal de [showCashShiftBlockingLoadingDialog].
void dismissCashShiftBlockingLoadingDialog() {
  dismissBlockingLoadingDialog();
}

/// Abre un bottom sheet del módulo cierre de caja con el patrón estándar.
void openCashShiftSheet(Widget sheet) {
  Get.bottomSheet<void>(
    sheet,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}
