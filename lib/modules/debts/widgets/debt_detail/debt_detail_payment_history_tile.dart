import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Una fila de abono dentro del bloque de historial agrupado.
class DebtDetailPaymentHistoryTile extends StatelessWidget {
  const DebtDetailPaymentHistoryTile({
    super.key,
    required this.payment,
    this.showBottomDivider = true,
  });

  final DebtPaymentModel payment;
  final bool showBottomDivider;

  static final _titleStyle = AppDesignTextStyles.boldInter14();
  static final _metaStyle = AppDesignTextStyles.regularInter12();
  static final _amountStyle = AppDesignTextStyles.extraBoldInter14();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppDesignColors.variationColdSurface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    size: 22,
                    color: AppDesignColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.financialAccountName,
                      style: _titleStyle,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          size: 14,
                          color: AppDesignColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            payment.paymentMethodLabel,
                            style: _metaStyle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '-${payment.amountCop.toCOP}',
                    style: _amountStyle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatDebtPaymentRowStamp(payment.createdAt),
                    style: _metaStyle,
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (showBottomDivider)
          const Divider(
            height: 1,
            thickness: 1,
            indent: 14,
            endIndent: 14,
            color: AppDesignColors.borderSubtle,
          ),
      ],
    );
  }
}
