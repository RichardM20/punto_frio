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
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resumen de abonos',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$paymentCount ${paymentCount == 1 ? 'abono' : 'abonos'}',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  totalAbonadoCop.toCOP,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.green.shade800,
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
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  pendienteCop.toCOP,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: pendienteCop > 0 ? AppDesignColors.error : AppDesignColors.primary,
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
