import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/loan_detail_controller.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/register_loan_payment_sheet.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/loan_summary_card.dart';

/// Detalle mobile en lista vertical.
class LoanDetailBodyMobile extends GetView<LoanDetailController> {
  const LoanDetailBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => _LoanDetailContent(compact: true, controller: controller));
  }
}

/// Detalle web: resumen a la izquierda, tablas a la derecha.
class LoanDetailBodyWeb extends GetView<LoanDetailController> {
  const LoanDetailBodyWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => _LoanDetailContent(compact: false, controller: controller));
  }
}

class _LoanDetailContent extends StatelessWidget {
  const _LoanDetailContent({
    required this.compact,
    required this.controller,
  });

  final bool compact;
  final LoanDetailController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.loading.value) {
      return const Center(child: CircularProgressIndicator());
    }
    final loan = controller.loan.value;
    if (loan == null) {
      return const Center(child: Text('Préstamo no encontrado'));
    }

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LoanSummaryCard(loan: loan),
        const SizedBox(height: 16),
        if (loan.isActive)
          PrimaryButton(
            label: 'Registrar abono',
            icon: Icons.payments_outlined,
            color: AppDesignColors.primary,
            onPressed: openRegisterLoanPaymentSheet,
          ),
      ],
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Plan de cuotas', style: AppDesignTextStyles.boldInter16()),
        const SizedBox(height: 8),
        _InstallmentsSection(
          installments: controller.installments,
          compact: compact,
        ),
        const SizedBox(height: 16),
        Text('Historial de abonos', style: AppDesignTextStyles.boldInter16()),
        const SizedBox(height: 8),
        _PaymentsSection(payments: controller.payments, compact: compact),
      ],
    );

    return RefreshIndicator(
      onRefresh: controller.refreshDetails,
      child: compact
          ? ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                summary,
                const SizedBox(height: 16),
                details,
              ],
            )
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 320, child: summary),
                  const SizedBox(width: 24),
                  Expanded(child: details),
                ],
              ),
            ),
    );
  }
}

class _InstallmentsSection extends StatelessWidget {
  const _InstallmentsSection({
    required this.installments,
    required this.compact,
  });

  final List<DailyLoanInstallmentModel> installments;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (installments.isEmpty) {
      return Text(
        'Sin cuotas planificadas.',
        style: AppDesignTextStyles.regularInter13(
          AppDesignColors.onSurfaceVariant,
        ),
      );
    }

    if (compact) {
      return Column(
        children: installments
            .map(
              (i) => ListTile(
                title: Text(
                  'Cuota ${i.installmentNumber} · ${formatShortDateTime(i.dueDate)}',
                ),
                subtitle: Text(i.isEstimated ? 'Estimada' : 'Fija'),
                trailing: Text(i.totalCop.toCOP),
              ),
            )
            .toList(),
      );
    }

    return DataTable(
      columns: const [
        DataColumn(label: Text('Cuota')),
        DataColumn(label: Text('Vence')),
        DataColumn(label: Text('Capital')),
        DataColumn(label: Text('Interés')),
        DataColumn(label: Text('Total')),
      ],
      rows: installments
          .map(
            (i) => DataRow(
              cells: [
                DataCell(Text('${i.installmentNumber}')),
                DataCell(Text(formatShortDateTime(i.dueDate))),
                DataCell(Text(i.capitalCop.toCOP)),
                DataCell(Text(i.interestCop.toCOP)),
                DataCell(Text(i.totalCop.toCOP)),
              ],
            ),
          )
          .toList(),
    );
  }
}

class _PaymentsSection extends StatelessWidget {
  const _PaymentsSection({required this.payments, required this.compact});

  final List<DailyLoanPaymentModel> payments;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return Text(
        'Sin abonos registrados.',
        style: AppDesignTextStyles.regularInter13(
          AppDesignColors.onSurfaceVariant,
        ),
      );
    }

    if (compact) {
      return Column(
        children: payments
            .map(
              (p) => ListTile(
                title: Text(p.amountCop.toCOP),
                subtitle: Text(
                  '${p.financialAccountName} · ${formatDebtPaymentRowStamp(p.createdAt)}',
                ),
                trailing: Text(
                  'Cap ${p.capitalCop.toCOP}',
                  style: AppDesignTextStyles.regularInter12(),
                ),
              ),
            )
            .toList(),
      );
    }

    return DataTable(
      columns: const [
        DataColumn(label: Text('Fecha')),
        DataColumn(label: Text('Monto')),
        DataColumn(label: Text('Capital')),
        DataColumn(label: Text('Interés')),
        DataColumn(label: Text('Cuenta')),
      ],
      rows: payments
          .map(
            (p) => DataRow(
              cells: [
                DataCell(Text(formatDebtPaymentRowStamp(p.createdAt))),
                DataCell(Text(p.amountCop.toCOP)),
                DataCell(Text(p.capitalCop.toCOP)),
                DataCell(Text(p.interestCop.toCOP)),
                DataCell(Text(p.financialAccountName)),
              ],
            ),
          )
          .toList(),
    );
  }
}
