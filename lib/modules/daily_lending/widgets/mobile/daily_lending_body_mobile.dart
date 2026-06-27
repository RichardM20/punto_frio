import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/borrowers_list.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/daily_lending_borrower_search_field.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_section_header.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_total_card.dart';

/// Cuerpo mobile del listado de deudores.
class DailyLendingBodyMobile extends GetView<DailyLendingController> {
  const DailyLendingBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const DailyLendingBorrowerSearchField(
          labelText: 'Buscar deudor',
          hintText: 'Nombre, teléfono o dirección',
        ),
        const SizedBox(height: 12),
        Obx(
          () => DailyLendingTotalCard(
            totalCop: controller.isSearching
                ? controller.visibleActiveRemainingCop
                : controller.totalActiveRemainingCop,
            subtitle: controller.isSearching ? 'Total filtrado' : null,
          ),
        ),
        const SizedBox(height: 16),
        Obx(
          () => DailyLendingSectionHeader(
            title: controller.isSearching ? 'Resultados' : 'Deudores recientes',
          ),
        ),
        const Expanded(child: BorrowersList(compact: true)),
      ],
    );
  }
}
