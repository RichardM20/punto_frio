import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_form/loan_borrower_form_dialog.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/borrower_list_item_card.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/borrower_list/daily_lending_borrowers_empty_state.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/borrower_initials_avatar.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Lista de deudores: tarjetas (mobile) o tabla (web).
class BorrowersList extends GetView<DailyLendingController> {
  const BorrowersList({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final query = controller.searchQuery.value;
      final list = controller.visibleBorrowers;
      if (list.isEmpty) {
        final isSearchEmpty =
            controller.borrowers.isNotEmpty && query.trim().isNotEmpty;
        return DailyLendingBorrowersEmptyState(
          compact: compact,
          isSearchEmpty: isSearchEmpty,
          onAddBorrower: isSearchEmpty ? null : _openNewBorrower,
        );
      }

      if (compact) {
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final borrower = list[index];
            return BorrowerListItemCard(
              borrower: borrower,
              pendingCop: controller.activeRemainingForBorrower(borrower.id),
              onTap: () => Get.toNamed(Routes.borrowerLoansPath(borrower.id)),
            );
          },
        );
      }

      return DailyLendingSurfaceCard(
        title: 'Listado de cobros',
        titleTrailing: Text(
          'Mostrando ${list.length} deudor${list.length == 1 ? '' : 'es'}',
          style: AppDesignTextStyles.regularInter12(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              AppDesignColors.surfaceContainerLow,
            ),
            headingTextStyle: AppDesignTextStyles.semiboldInter11(
              AppDesignColors.onSurfaceVariant,
            ).copyWith(letterSpacing: 0.4),
            columns: const [
              DataColumn(label: Text('DEUDOR'), columnWidth: FlexColumnWidth()),
              DataColumn(
                label: Text('TELÉFONO'),
                columnWidth: FlexColumnWidth(),
              ),
              DataColumn(
                label: Text('DIRECCIÓN'),
                columnWidth: FlexColumnWidth(),
              ),
              DataColumn(
                label: Text('POR COBRAR'),
                columnWidth: FlexColumnWidth(),
              ),
            ],
            rows: list.map((borrower) {
              final pending = controller.activeRemainingForBorrower(
                borrower.id,
              );
              return DataRow(
                onSelectChanged: (_) =>
                    Get.toNamed(Routes.borrowerLoansPath(borrower.id)),
                cells: [
                  DataCell(
                    Row(
                      spacing: 8,
                      children: [
                        BorrowerInitialsAvatar(fullName: borrower.fullName),
                        Expanded(
                          child: Text(
                            borrower.fullName,
                            style: AppDesignTextStyles.semiboldInter14(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DataCell(Text(borrower.phone)),
                  DataCell(
                    Text(
                      borrower.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
        ),
      );
    });
  }

  Future<void> _openNewBorrower() async {
    final id = await showLoanBorrowerFormDialog();
    if (id != null && id.isNotEmpty) {
      Get.toNamed(Routes.borrowerLoansPath(id));
    }
  }
}
