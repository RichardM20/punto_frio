import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Un abono en el historial del detalle de deuda.
class DebtPaymentListTileCard extends StatelessWidget {
  const DebtPaymentListTileCard({super.key, required this.payment});

  final DebtPaymentModel payment;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(payment.amountCop.toCOP),
        subtitle: Text(
          '${payment.financialAccountName} · ${formatShortDateTime(payment.createdAt)}',
        ),
      ),
    );
  }
}
