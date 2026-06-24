import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/loan_detail/loan_detail_content.dart';

/// Detalle mobile en lista vertical.
class LoanDetailBodyMobile extends StatelessWidget {
  const LoanDetailBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return LoanDetailContent(compact: true);
  }
}
