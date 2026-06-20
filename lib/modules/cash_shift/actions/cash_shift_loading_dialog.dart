import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Modal de carga bloqueante (p. ej. sobre sheet o diálogo de apertura/cierre).
void showCashShiftBlockingLoadingDialog({
  required String title,
  required String subtitle,
}) {
  Get.dialog<void>(
    CustomLoadingDialog(
      body: AsyncLoadingDialogContent(
        title: title,
        subtitle: subtitle,
      ),
    ),
    barrierDismissible: false,
  );
}

/// Cierra el modal de [showCashShiftBlockingLoadingDialog].
///
/// No usar [Get.isDialogOpen]: con un bottom sheet debajo GetX a veces no lo detecta.
void dismissCashShiftBlockingLoadingDialog() {
  final overlay = Get.overlayContext;
  if (overlay == null) return;
  final navigator = Navigator.of(overlay);
  if (navigator.canPop()) {
    navigator.pop();
  }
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
