import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final bool isLoading;
  final double? width;
  final double? height;

  /// Si es `false`, el botón solo ocupa el ancho de su etiqueta (diálogos).
  final bool fullWidth;

  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.color,
    this.isLoading = false,
    this.width,
    this.height,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final h = height ?? 55;
    final iconSize = h / 2.5;
    final bg = color ?? AppDesignColors.primary;
    final enabled = onPressed != null && !isLoading;
    final displayLabel = isLoading ? 'Cargando...' : label;
    final multiline = displayLabel.contains('\n');

    final labelStyle = multiline
        ? AppDesignTextStyles.boldInter13(
            AppDesignColors.onPrimary,
          ).copyWith(height: 1.15)
        : AppDesignTextStyles.boldInter16(AppDesignColors.onPrimary);

    final labelText = Text(
      displayLabel,
      textAlign: icon != null ? TextAlign.center : null,
      maxLines: multiline ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: labelStyle,
    );

    final buttonChild = icon != null
        ? Row(
            spacing: 8,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: iconSize),
              if (multiline)
                Flexible(child: labelText)
              else
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.center,
                    child: labelText,
                  ),
                ),
            ],
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: labelText,
          );

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: AppDesignColors.onPrimary,
        disabledBackgroundColor: AppDesignColors.surfaceContainerLow,
        disabledForegroundColor: AppDesignColors.outline,
        elevation: enabled ? 2 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: multiline
            ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
            : null,
      ),
      child: buttonChild,
    );

    if (fullWidth) {
      return SizedBox(
        width: width ?? double.infinity,
        height: h,
        child: button,
      );
    }
    return SizedBox(height: h, child: button);
  }
}

/// Variante con borde del [PrimaryButton]; útil para acciones secundarias (p. ej. cancelar).
class OutlinedPrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final bool isLoading;
  final double? width;
  final double? height;

  /// Si es `false`, el botón solo ocupa el ancho de su etiqueta (filas / toolbars).
  final bool fullWidth;

  const OutlinedPrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.isLoading = false,
    this.width,
    this.height,
    this.fullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppDesignColors.primary;
    final h = height ?? 55;
    final button = OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: Icon(icon, size: h / 2.5),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            isLoading ? 'Cargando...' : label,
            style: AppDesignTextStyles.semiboldInter14(accent),
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: BorderSide(color: accent, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

    if (fullWidth) {
      return SizedBox(width: width ?? double.infinity, height: h, child: button);
    }
    return SizedBox(width: width, height: h, child: button);
  }
}
