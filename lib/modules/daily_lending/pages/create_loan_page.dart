import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/mobile/create_loan_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/web/create_loan_body_web.dart';

class CreateLoanPage extends GetView<CreateLoanController> {
  const CreateLoanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScaffold(
      title: 'Nuevo préstamo',
      bodyMobile: CreateLoanBodyMobile(),
      bodyWeb: CreateLoanBodyWeb(),
    );
  }
}
