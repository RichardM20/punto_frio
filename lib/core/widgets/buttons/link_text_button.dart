import 'package:flutter/material.dart';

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

  /// Por defecto [ColorScheme.primary] del tema.
  final Color? color;

  /// Padding compacto para alinear con chips en filtros.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;

    final textStyle = dense
        ? TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: accent,
            decoration: TextDecoration.underline,
            decorationColor: accent,
          )
        : theme.textTheme.labelLarge?.copyWith(
            color: accent,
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
