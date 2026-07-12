import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/loan_detail_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/loan_detail_body_web.dart';

class LoanDetailPage extends GetView<LoanDetailController> {
  const LoanDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Detalle del préstamo',
      bodyMobile: const LoanDetailBodyMobile(),
      bodyWeb: const LoanDetailBodyWeb(),
    );
  }
}
