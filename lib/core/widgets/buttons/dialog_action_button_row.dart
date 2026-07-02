import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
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
          TextButton(
            onPressed: isLoading ? null : onSecondary,
            style: TextButton.styleFrom(
              foregroundColor: AppDesignColors.onSurfaceVariant,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: const RoundedRectangleBorder(),
            ),
            child: Text(
              secondaryLabel,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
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
