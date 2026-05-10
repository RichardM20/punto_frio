import 'package:flutter/material.dart';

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
        const TextStyle(
          fontSize: 14,
          color: Colors.black,
          fontWeight: FontWeight.w600,
        );
    final valueStyle =
        this.valueStyle ?? const TextStyle(fontSize: 14, color: Colors.black);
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
