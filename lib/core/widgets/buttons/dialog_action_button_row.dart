import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/widgets/buttons/cancel_text_button.dart';
import 'package:punto_frio_donde_angel/core/widgets/buttons/custom_botton.dart';

/// Acciones de diálogo: cancelar como [TextButton] plano + principal sin icono, alineadas a la derecha.
class DialogActionButtonRow extends StatelessWidget {
  const DialogActionButtonRow({
    super.key,
    required this.secondaryLabel,
    required this.primaryLabel,
    this.onSecondary,
    this.onPrimary,
    this.isLoading = false,
    this.showSecondary = true,
    this.height = 48,
  });

  final String secondaryLabel;
  final String primaryLabel;
  final VoidCallback? onSecondary;
  final VoidCallback? onPrimary;
  final bool isLoading;
  final bool showSecondary;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSecondary) ...[
          CancelTextButton(
            label: secondaryLabel,
            onPressed: onSecondary,
            isLoading: isLoading,
          ),
          const SizedBox(width: 8),
        ],
        PrimaryButton(
          label: primaryLabel,
          onPressed: onPrimary,
          isLoading: isLoading,
          height: height,
          fullWidth: false,
        ),
      ],
    );
  }
}
