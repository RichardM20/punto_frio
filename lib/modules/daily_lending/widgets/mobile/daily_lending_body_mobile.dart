import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/borrowers_list.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_section_header.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_total_card.dart';

/// Cuerpo mobile del listado de deudores.
class DailyLendingBodyMobile extends GetView<DailyLendingController> {
  const DailyLendingBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTextField(
          controller: controller.searchController,
          labelText: 'Buscar deudor',
          icon: Icons.search,
          validator: (_) => null,
        ),
        const SizedBox(height: 12),
        Obx(
          () => DailyLendingTotalCard(
            totalCop: controller.totalActiveRemainingCop,
          ),
        ),
        const SizedBox(height: 16),
        const DailyLendingSectionHeader(title: 'Deudores recientes'),
        const Expanded(child: BorrowersList(compact: true)),
      ],
    );
  }
}
