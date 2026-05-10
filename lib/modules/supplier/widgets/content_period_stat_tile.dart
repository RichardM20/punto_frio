import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

class ContentPeriodStatTile extends StatelessWidget {
  const ContentPeriodStatTile({
    super.key,
    required this.supplier,
    required this.paymentPeriodTotalCop,
  });
  final SupplierModel supplier;

  final int paymentPeriodTotalCop;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: PeriodStatTile(
              label: 'Total por pagar',
              amountCop: supplier.outstandingDebtCop,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: PeriodStatTile(
              label: 'Total pagado',
              amountCop: paymentPeriodTotalCop,
            ),
          ),
        ],
      ),
    );
  }
}
