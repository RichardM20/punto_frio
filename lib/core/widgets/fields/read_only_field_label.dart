import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Etiqueta en mayúsculas para campos de solo lectura (tarjetas de resumen).
///
/// Estilo: 11 px, semibold, espaciado de letras 0.6, gris.
class ReadOnlyFieldLabel extends StatelessWidget {
  const ReadOnlyFieldLabel(this.text, {super.key});

  /// Texto de la etiqueta (p. ej. «CONVERSIÓN», «PRECIO FRÍA»).
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppDesignTextStyles.semiboldInter11(
        AppDesignColors.onSurfaceVariant,
      ).copyWith(letterSpacing: 0.6),
    );
  }
}
