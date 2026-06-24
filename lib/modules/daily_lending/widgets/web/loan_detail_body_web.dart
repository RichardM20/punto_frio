import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_content.dart';

/// Detalle web: resumen a la izquierda, tablas a la derecha.
class LoanDetailBodyWeb extends StatelessWidget {
  const LoanDetailBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return LoanDetailContent(compact: false);
  }
}
