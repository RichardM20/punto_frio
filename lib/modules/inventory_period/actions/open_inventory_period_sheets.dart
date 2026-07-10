import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_sheet.dart';

void _openProductCountCapture({
  required String title,
  required String subtitle,
  required List<ProductModel> products,
  required Map<String, int> initialUnits,
  required bool showCopyFromStock,
  required bool showDiscountField,
  required bool isSubmitting,
  required String confirmLabel,
  required Future<void> Function(Map<String, int> units, int discountCop)
      onConfirm,
}) {
  final useModal = PlatformLayout.usesWideLayoutForCurrentView;
  final sheet = InventoryPeriodProductCountSheet(
    title: title,
    subtitle: subtitle,
    products: products,
    initialUnits: initialUnits,
    showCopyFromStock: showCopyFromStock,
    showDiscountField: showDiscountField,
    isSubmitting: isSubmitting,
    confirmLabel: confirmLabel,
    onConfirm: onConfirm,
    useModalShell: useModal,
  );

  if (useModal) {
    Get.dialog<void>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: sheet,
      ),
      barrierDismissible: !isSubmitting,
    );
    return;
  }

  Get.bottomSheet<void>(
    sheet,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Abre sheet/modal para capturar inventario inicial.
void openInventoryPeriodOpenSheet({
  required List<ProductModel> products,
  required Map<String, int> initialUnits,
  required Future<void> Function(Map<String, int> units) onConfirm,
  required bool isSubmitting,
}) {
  _openProductCountCapture(
    title: 'Inventario inicial',
    subtitle: 'Indica las unidades base por producto al iniciar el arqueo.',
    products: products,
    initialUnits: initialUnits,
    showCopyFromStock: true,
    showDiscountField: false,
    isSubmitting: isSubmitting,
    confirmLabel: 'Iniciar arqueo',
    onConfirm: (units, _) => onConfirm(units),
  );
}

/// Abre sheet/modal para conteo final y descuento del periodo.
void openInventoryPeriodCloseSheet({
  required List<ProductModel> products,
  required Map<String, int> initialUnits,
  required Future<void> Function(Map<String, int> units, int discountCop)
      onConfirm,
  required bool isSubmitting,
}) {
  _openProductCountCapture(
    title: 'Conteo final',
    subtitle:
        'Ingresa las unidades que quedan en inventario y el descuento del periodo.',
    products: products,
    initialUnits: initialUnits,
    showCopyFromStock: false,
    showDiscountField: true,
    isSubmitting: isSubmitting,
    confirmLabel: 'Cerrar arqueo',
    onConfirm: onConfirm,
  );
}
