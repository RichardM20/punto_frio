import 'package:flutter/material.dart';

import 'read_only_field_label.dart';

/// Columna etiqueta + hijo, pensada para repartir espacio en un [Row] (`Expanded`).
///
/// El [child] suele ser un [ReadOnlyValueBox]; permite estilos distintos por columna.
class LabeledReadOnlyField extends StatelessWidget {
  const LabeledReadOnlyField({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        spacing: 6,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [ReadOnlyFieldLabel(label), child],
      ),
    );
  }
}
