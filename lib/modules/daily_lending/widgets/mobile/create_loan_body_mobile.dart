import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/create_loan_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/create_loan/create_loan_narrow_body.dart';

/// Formulario mobile en columna única con scroll + botón fijo al pie.
class CreateLoanBodyMobile extends GetView<CreateLoanController> {
  const CreateLoanBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return const CreateLoanNarrowBody();
  }
}
