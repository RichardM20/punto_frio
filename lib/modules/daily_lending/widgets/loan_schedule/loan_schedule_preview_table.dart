import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tabla de preview del plan de cuotas.
class LoanSchedulePreviewTable extends StatelessWidget {
  const LoanSchedulePreviewTable({
    super.key,
    required this.preview,
  });

  final DailyLoanSchedulePreview preview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summaryRow('Capital', preview.principalCop.toCOP),
        _summaryRow('Interés total', preview.totalInterestCop.toCOP),
        _summaryRow('Total a pagar', preview.totalDueCop.toCOP, bold: true),
        if (preview.isEstimated) ...[
          const SizedBox(height: 8),
          Text(
            'Plan estimado (interés variable según días transcurridos).',
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 36,
            dataRowMinHeight: 36,
            dataRowMaxHeight: 44,
            columns: const [
              DataColumn(label: Text('Cuota')),
              DataColumn(label: Text('Vence')),
              DataColumn(label: Text('Capital')),
              DataColumn(label: Text('Interés')),
              DataColumn(label: Text('Total')),
            ],
            rows: preview.installments.map((row) {
              return DataRow(
                cells: [
                  DataCell(Text('${row.installmentNumber}')),
                  DataCell(Text(formatShortDateTime(row.dueDate))),
                  DataCell(Text(row.capitalCop.toCOP)),
                  DataCell(Text(row.interestCop.toCOP)),
                  DataCell(Text(row.totalCop.toCOP)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = bold
        ? AppDesignTextStyles.boldInter14()
        : AppDesignTextStyles.regularInter13();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
