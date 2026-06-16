import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift.dart';

/// Placeholder hasta Fase 2 del módulo de cierre de caja (turnos y arqueo).

class CashShiftPlaceholderPageWeb extends StatelessWidget {
  const CashShiftPlaceholderPageWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [CashShiftEmptyScreen()],
    );
  }
}
