import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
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
          label: 'Buscar deudor',
          icon: Icons.search,
          validator: (_) => null,
        ),
        const SizedBox(height: 12),
        Obx(
          () => DailyLendingTotalCard(
            totalCop: controller.totalActiveRemainingCop,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: _BorrowersList(compact: true)),
      ],
    );
  }
}

/// Cuerpo web del listado: KPI + tabla ancha.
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
            Expanded(
              flex: 2,
              child: CustomTextField(
                controller: controller.searchController,
                label: 'Buscar deudor',
                icon: Icons.search,
                validator: (_) => null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Obx(
                () => DailyLendingTotalCard(
                  totalCop: controller.totalActiveRemainingCop,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Expanded(child: _BorrowersList(compact: false)),
      ],
    );
  }
}

class _BorrowersList extends GetView<DailyLendingController> {
  const _BorrowersList({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.visibleBorrowers;
      if (list.isEmpty) {
        return Center(
          child: Text(
            'No hay deudores registrados.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        );
      }

      if (compact) {
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) =>
              _borrowerTile(list[index]),
        );
      }

      return SingleChildScrollView(
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            AppDesignColors.surfaceContainerLow,
          ),
          columns: const [
            DataColumn(label: Text('Deudor')),
            DataColumn(label: Text('Teléfono')),
            DataColumn(label: Text('Dirección')),
            DataColumn(label: Text('Por cobrar')),
          ],
          rows: list.map((borrower) {
            final pending = controller.activeRemainingForBorrower(borrower.id);
            return DataRow(
              onSelectChanged: (_) =>
                  Get.toNamed(Routes.borrowerLoansPath(borrower.id)),
              cells: [
                DataCell(Text(borrower.fullName)),
                DataCell(Text(borrower.phone)),
                DataCell(Text(borrower.address)),
                DataCell(
                  Text(
                    pending.toCOP,
                    style: AppDesignTextStyles.boldInter14(
                      AppDesignColors.primary,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _borrowerTile(LoanBorrowerModel borrower) {
    final pending = controller.activeRemainingForBorrower(borrower.id);
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      tileColor: AppDesignColors.surface,
      title: Text(borrower.fullName),
      subtitle: Text(
        borrower.phone.isEmpty ? borrower.address : borrower.phone,
      ),
      trailing: Text(
        pending.toCOP,
        style: AppDesignTextStyles.boldInter14(AppDesignColors.primary),
      ),
      onTap: () => Get.toNamed(Routes.borrowerLoansPath(borrower.id)),
    );
  }
}
