import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift.dart';

/// Placeholder hasta Fase 2 del módulo de cierre de caja (turnos y arqueo).
class CashShiftPlaceholderPage extends StatelessWidget {
  const CashShiftPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Cierre de caja',
      bodyMobile: CashShiftPlaceholderPageMobile(),
      bodyWeb: CashShiftPlaceholderPageWeb(),
    );
  }
}
