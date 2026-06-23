import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/borrower_loans_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/borrower_contact_actions.dart';

/// Cuerpo mobile: cabecera del deudor + lista de préstamos.
class BorrowerLoansBodyMobile extends GetView<BorrowerLoansController> {
  const BorrowerLoansBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value && controller.loans.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      final borrower = controller.borrower.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (borrower != null) _BorrowerHeader(borrower: borrower),
          Expanded(child: _LoansList(compact: true)),
        ],
      );
    });
  }
}

/// Cuerpo web: cabecera en fila + tabla de préstamos.
class BorrowerLoansBodyWeb extends GetView<BorrowerLoansController> {
  const BorrowerLoansBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value && controller.loans.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      final borrower = controller.borrower.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (borrower != null) _BorrowerHeader(borrower: borrower, wide: true),
          const SizedBox(height: 16),
          const Expanded(child: _LoansList(compact: false)),
        ],
      );
    });
  }
}

class _BorrowerHeader extends GetView<BorrowerLoansController> {
  const _BorrowerHeader({required this.borrower, this.wide = false});

  final LoanBorrowerModel borrower;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (borrower.address.isNotEmpty) Text(borrower.address),
        const SizedBox(height: 8),
        BorrowerContactActions(borrower: borrower),
        const SizedBox(height: 8),
        Text(
          'Saldo activo: ${controller.totalRemainingCop.toCOP}',
          style: AppDesignTextStyles.boldInter16(AppDesignColors.primary),
        ),
      ],
    );

    if (!wide) return Padding(padding: const EdgeInsets.only(bottom: 12), child: content);

    return Material(
      color: AppDesignColors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: content),
    );
  }
}

class _LoansList extends GetView<BorrowerLoansController> {
  const _LoansList({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (controller.loans.isEmpty) {
      return Center(
        child: Text(
          'Sin préstamos registrados.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
      );
    }

    if (compact) {
      return ListView.separated(
        itemCount: controller.loans.length,
        separatorBuilder: (_, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _loanTile(controller.loans[index]),
      );
    }

    return SingleChildScrollView(
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          AppDesignColors.surfaceContainerLow,
        ),
        columns: const [
          DataColumn(label: Text('Capital')),
          DataColumn(label: Text('Interés')),
          DataColumn(label: Text('Modo')),
          DataColumn(label: Text('Estado')),
          DataColumn(label: Text('Pendiente')),
        ],
        rows: controller.loans.map((loan) {
          return DataRow(
            onSelectChanged: (_) =>
                Get.toNamed(Routes.dailyLoanDetailPath(loan.id)),
            cells: [
              DataCell(Text(loan.principalCop.toCOP)),
              DataCell(Text('${loan.interestRatePercent.toStringAsFixed(0)}%')),
              DataCell(
                Text(
                  loan.interestMode == DailyLoanInterestMode.fixed
                      ? 'Fijo'
                      : 'Variable',
                ),
              ),
              DataCell(
                Text(
                  loan.status == DailyLoanStatus.paid ? 'Pagado' : 'Activo',
                ),
              ),
              DataCell(Text(loan.remainingAmountCop.toCOP)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _loanTile(DailyLoanModel loan) {
    final statusLabel =
        loan.status == DailyLoanStatus.paid ? 'Pagado' : 'Activo';
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      title: Text(
        '${loan.principalCop.toCOP} · ${loan.interestRatePercent.toStringAsFixed(0)}%',
      ),
      subtitle: Text(
        '$statusLabel · ${loan.interestMode == DailyLoanInterestMode.fixed ? 'Fijo' : 'Variable'}',
      ),
      trailing: Text(loan.remainingAmountCop.toCOP),
      onTap: () => Get.toNamed(Routes.dailyLoanDetailPath(loan.id)),
    );
  }
}
