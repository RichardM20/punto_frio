import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Abre un bottom sheet del módulo cierre de caja con el patrón estándar.
void openCashShiftSheet(Widget sheet) {
  Get.bottomSheet<void>(
    sheet,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Pie dual para sheets mobile (cancelar / acción principal).
Widget cashShiftSheetDualFooter({
  required String secondaryLabel,
  required String primaryLabel,
  required IconData primaryIcon,
  VoidCallback? onSecondary,
  VoidCallback? onPrimary,
  double height = 48,
}) {
  return Row(
    children: [
      Expanded(
        child: OutlinedPrimaryButton(
          label: secondaryLabel,
          icon: Icons.close,
          onPressed: onSecondary ?? () => Get.back<void>(),
          height: height,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: PrimaryButton(
          label: primaryLabel,
          icon: primaryIcon,
          onPressed: onPrimary,
          height: height,
        ),
      ),
    ],
  );
}

/// Acciones alineadas a la derecha en diálogos web.
Widget cashShiftDialogActions({
  required String secondaryLabel,
  required String primaryLabel,
  required IconData primaryIcon,
  VoidCallback? onSecondary,
  VoidCallback? onPrimary,
  bool showSecondary = true,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      if (showSecondary) ...[
        SizedBox(
          width: 140,
          child: OutlinedPrimaryButton(
            label: secondaryLabel,
            icon: Icons.close,
            onPressed: onSecondary ?? () => Get.back<void>(),
            height: 48,
          ),
        ),
        const SizedBox(width: 12),
      ],
      SizedBox(
        width: showSecondary ? 200 : double.infinity,
        child: PrimaryButton(
          label: primaryLabel,
          icon: primaryIcon,
          onPressed: onPrimary,
          height: 48,
        ),
      ),
    ],
  );
}

Widget cashShiftWizardStepLabel(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: AppDesignTextStyles.regularInter14(
        AppDesignColors.onSurfaceVariant,
      ),
    ),
  );
}
