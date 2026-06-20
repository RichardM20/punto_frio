import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/widgets/buttons/custom_botton.dart';

/// Fila centrada de acción secundaria + principal (diálogos y sheets).
class DualActionButtonRow extends StatelessWidget {
  const DualActionButtonRow({
    super.key,
    required this.secondaryLabel,
    required this.primaryLabel,
    required this.primaryIcon,
    this.secondaryIcon = Icons.close,
    this.onSecondary,
    this.onPrimary,
    this.isLoading = false,
    this.showSecondary = true,
    this.buttonWidth = 140,
    this.height = 48,
  });

  final String secondaryLabel;
  final String primaryLabel;
  final IconData primaryIcon;
  final IconData secondaryIcon;
  final VoidCallback? onSecondary;
  final VoidCallback? onPrimary;
  final bool isLoading;
  final bool showSecondary;
  final double buttonWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSecondary) ...[
          SizedBox(
            width: buttonWidth,
            child: OutlinedPrimaryButton(
              label: secondaryLabel,
              icon: secondaryIcon,
              onPressed: isLoading ? null : onSecondary,
              height: height,
            ),
          ),
          const SizedBox(width: 12),
        ],
        SizedBox(
          width: buttonWidth,
          child: PrimaryButton(
            isLoading: isLoading,
            label: primaryLabel,
            icon: primaryIcon,
            onPressed: onPrimary,
            height: height,
          ),
        ),
      ],
    );
  }
}
