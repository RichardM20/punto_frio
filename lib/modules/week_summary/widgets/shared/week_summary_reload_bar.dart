import 'package:flutter/material.dart';

/// Barra de progreso al recargar el snapshot con datos previos en pantalla.
class WeekSummaryReloadBar extends StatelessWidget {
  const WeekSummaryReloadBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Actualizando datos del resumen',
      child: const LinearProgressIndicator(minHeight: 2),
    );
  }
}
