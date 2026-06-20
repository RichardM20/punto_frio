import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Helpers de composición UI para sheets y diálogos del módulo cierre de caja.
///
/// Orquestación y carga async: ver [cash_shift_loading_dialog.dart] y
/// [cash_shift_flow.dart] en `actions/`.

/// Pie dual para sheets mobile (cancelar / acción principal), centrado.
Widget cashShiftSheetDualFooter({
  required String secondaryLabel,
  required String primaryLabel,
  required IconData primaryIcon,
  IconData secondaryIcon = Icons.close,
  VoidCallback? onSecondary,
  VoidCallback? onPrimary,
  double height = 48,
  bool isLoading = false,
}) {
  return Center(
    child: DualActionButtonRow(
      secondaryLabel: secondaryLabel,
      primaryLabel: primaryLabel,
      primaryIcon: primaryIcon,
      secondaryIcon: secondaryIcon,
      onSecondary: isLoading ? null : onSecondary ?? () => Get.back<void>(),
      onPrimary: isLoading ? null : onPrimary,
      isLoading: isLoading,
      height: height,
    ),
  );
}

/// Acciones alineadas a la derecha en diálogos web.
Widget cashShiftDialogActions({
  required String secondaryLabel,
  required String primaryLabel,
  required IconData primaryIcon,
  IconData secondaryIcon = Icons.close,
  VoidCallback? onSecondary,
  VoidCallback? onPrimary,
  bool showSecondary = true,
  bool isLoading = false,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      if (showSecondary) ...[
        SizedBox(
          width: 140,
          child: OutlinedPrimaryButton(
            label: secondaryLabel,
            icon: secondaryIcon,
            onPressed: isLoading ? null : onSecondary ?? () => Get.back<void>(),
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
          onPressed: isLoading ? null : onPrimary,
          isLoading: isLoading,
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
