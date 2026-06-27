import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/borrowers_list.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/daily_lending_borrower_search_field.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_total_card.dart';

/// Cuerpo web del listado: búsqueda + KPI + tabla ancha.
class DailyLendingBodyWeb extends GetView<DailyLendingController> {
  const DailyLendingBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              flex: 2,
              child: DailyLendingBorrowerSearchField(
                labelText: 'Buscar deudor',
                hintText: 'Nombre, teléfono o dirección',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Obx(
                () => DailyLendingTotalCard(
                  totalCop: controller.isSearching
                      ? controller.visibleActiveRemainingCop
                      : controller.totalActiveRemainingCop,
                  subtitle: controller.isSearching ? 'Total filtrado' : null,
                  variant: DailyLendingTotalCardVariant.web,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Expanded(child: BorrowersList(compact: false)),
      ],
    );
  }
}
