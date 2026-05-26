import 'package:flutter/material.dart';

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
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: Colors.grey.shade600,
      ),
    );
  }
}
