import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Totales del bloque de abonos.
class DebtDetailPaymentsFooter extends StatelessWidget {
  const DebtDetailPaymentsFooter({
    super.key,
    required this.paymentCount,
    required this.totalAbonadoCop,
    required this.pendienteCop,
  });

  final int paymentCount;
  final int totalAbonadoCop;
  final int pendienteCop;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppDesignColors.divider.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resumen de abonos',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$paymentCount ${paymentCount == 1 ? 'abono' : 'abonos'}',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                Text(
                  totalAbonadoCop.toCOP,
                  style: AppDesignTextStyles.extraBoldInter16(
                    AppDesignColors.onSuccessStrong,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Saldo pendiente',
                  style: AppDesignTextStyles.semiboldInter14(
                    AppDesignColors.onSurface,
                  ),
                ),
                Text(
                  pendienteCop.toCOP,
                  style: AppDesignTextStyles.extraBoldInter16(
                    pendienteCop > 0
                        ? AppDesignColors.error
                        : AppDesignColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
