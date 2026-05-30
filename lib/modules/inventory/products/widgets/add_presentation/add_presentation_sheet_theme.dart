import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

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
        style: AppDesignTextStyles.semiboldInter11().copyWith(letterSpacing: 0.6),
      ),
    );
  }
}
