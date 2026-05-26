import 'package:flutter/material.dart';

/// Etiqueta de sección en mayúsculas (PERIODO, CATEGORÍAS).
class HistorySalesFilterSectionLabel extends StatelessWidget {
  const HistorySalesFilterSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: Colors.grey.shade600,
      ),
    );
  }
}
