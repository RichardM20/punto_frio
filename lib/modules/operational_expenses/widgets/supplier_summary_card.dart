import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Resumen principal del proveedor en su detalle.
class SupplierSummaryCard extends StatelessWidget {
  const SupplierSummaryCard({
    super.key,
    required this.supplier,
    required this.debtPeriodTotalCop,
    required this.paymentPeriodTotalCop,
  });

  final SupplierModel supplier;
  final int debtPeriodTotalCop;
  final int paymentPeriodTotalCop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            supplier.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Saldo pendiente actual: ${supplier.outstandingBalanceCop.toCOP}',
          ),
          const SizedBox(height: 4),
          Text('Total nuevas deudas (periodo): ${debtPeriodTotalCop.toCOP}'),
          const SizedBox(height: 2),
          Text('Total abonos (periodo): ${paymentPeriodTotalCop.toCOP}'),
        ],
      ),
    );
  }
}
