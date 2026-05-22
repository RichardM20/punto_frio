import 'package:flutter/material.dart';

/// Estilo de etiqueta de campo en el bottom sheet «Agregar Presentación».
/// Etiqueta de sección en mayúsculas dentro del bottom sheet de presentación.
class AddPresentationSheetLabel extends StatelessWidget {
  const AddPresentationSheetLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }
}
