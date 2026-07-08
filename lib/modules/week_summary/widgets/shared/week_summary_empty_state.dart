import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Estado vacío cuando no hay snapshot del resumen.
class WeekSummaryEmptyState extends StatelessWidget {
  const WeekSummaryEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label:
          'Sin datos del resumen. Desliza hacia abajo para actualizar o revisa la conexión.',
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Sin datos. Tira para actualizar o revisa la conexión.',
          textAlign: TextAlign.center,
          style: AppDesignTextStyles.regularInter14(),
        ),
      ),
    );
  }
}
