import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Resumen de cabecera en [DebtDetailPage].
class DebtDetailSummaryCard extends StatelessWidget {
  const DebtDetailSummaryCard({super.key, required this.debt});

  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final open = debt.status == DebtStatus.open;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              debt.debtorName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('Estado: ${open ? 'Abierta' : 'Pagada'}'),
            if (debt.saleId != null && debt.saleId!.isNotEmpty)
              Text('Venta: ${debt.saleId}'),
            const SizedBox(height: 8),
            Text('Total pactado: ${debt.totalAmountCop.toCOP}'),
            Text('Abonado: ${debt.paidAmountCop.toCOP}'),
            Text(
              'Pendiente: ${debt.remainingAmountCop.toCOP}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
