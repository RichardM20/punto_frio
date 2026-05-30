import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Acción de texto plano (enlace), p. ej. «Ver más» o «Ver todo».
///
/// Usar en cabeceras de sección o junto a chips; [dense] reduce padding para [Wrap].
class LinkTextButton extends StatelessWidget {
  const LinkTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Por defecto [AppDesignColors.primary].
  final Color? color;

  /// Padding compacto para alinear con chips en filtros.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppDesignColors.primary;

    final textStyle = dense
        ? AppDesignTextStyles.semiboldInter13(accent).copyWith(
            decoration: TextDecoration.underline,
            decorationColor: accent,
          )
        : AppDesignTextStyles.semiboldInter14(accent).copyWith(
            fontWeight: FontWeight.w700,
          );

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: accent,
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: dense ? Size.zero : null,
        tapTargetSize: dense ? MaterialTapTargetSize.shrinkWrap : null,
      ),
      child: Text(label, style: textStyle),
    );
  }
}
