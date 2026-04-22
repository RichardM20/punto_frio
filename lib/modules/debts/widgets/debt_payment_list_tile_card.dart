import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Abono en historial: reutiliza [DocumentLineDetailCard] y fechas centralizadas.
class DebtPaymentListTileCard extends StatelessWidget {
  const DebtPaymentListTileCard({super.key, required this.payment});

  final DebtPaymentModel payment;

  @override
  Widget build(BuildContext context) {
    final typeLabel =
        AccountType.fromValue(payment.financialAccountType).displayName;
    final meta =
        '${payment.paymentMethodLabel} · $typeLabel · ${formatShortDateTime(payment.createdAt)}';

    return DocumentLineDetailCard(
      productName: payment.financialAccountName,
      metaLine: meta,
      amountCopFormatted: payment.amountCop.toCOP,
      amountColor: Colors.green.shade700,
    );
  }
}
