import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Texto enriquecido reusable para pares "Etiqueta: valor".
///
/// Útil en subtítulos y metadata de tarjetas cuando se quiere resaltar el valor
/// sin crear un `RichText` ad-hoc en cada pantalla.
class LabeledRichText extends StatelessWidget {
  const LabeledRichText({
    super.key,
    required this.label,
    required this.value,
    this.labelStyle,
    this.valueStyle,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;
  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final labelStyle =
        this.labelStyle ??
        AppDesignTextStyles.semiboldInter14(AppDesignColors.onSurface);
    final valueStyle =
        this.valueStyle ??
        AppDesignTextStyles.regularInter14(AppDesignColors.onSurface);
    return RichText(
      maxLines: maxLines,
      overflow: overflow,
      text: TextSpan(
        children: [
          TextSpan(text: label, style: labelStyle),
          TextSpan(text: value, style: valueStyle),
        ],
      ),
    );
  }
}
