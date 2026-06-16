import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/pages/cash_shift_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/pages/cash_shift_body_web.dart';

/// Pantalla principal de cierre de caja (turnos y arqueo).
class CashShiftPage extends StatelessWidget {
  const CashShiftPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Cierre de caja',
      bodyMobile: const CashShiftBodyMobile(),
      bodyWeb: const CashShiftBodyWeb(),
    );
  }
}
