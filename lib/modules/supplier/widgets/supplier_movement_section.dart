import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Lista visual de movimientos (abonos o deudas) en detalle de proveedor.
class SupplierMovementSection extends StatelessWidget {
  const SupplierMovementSection({super.key, required this.movements});

  final List<SupplierBalanceMovementModel> movements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (movements.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppDesignColors.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                Icon(Icons.inbox_outlined, color: AppDesignColors.outline, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sin registros para este periodo.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      children: movements
          .map(
            (movement) => Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: Icon(
                  movement.movementType == SupplierMovementType.payment
                      ? Icons.payments_outlined
                      : Icons.receipt_long_outlined,
                  color: movement.movementType == SupplierMovementType.payment
                      ? Colors.green
                      : Colors.red,
                ),
                title: Text(
                  formatShortDateWithDayNameEs(movement.movementDate),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movement.note),

                      if (movement.financialAccountName.isNotEmpty)
                        LabeledRichText(
                          label: 'Cuenta: ',
                          value: movement.financialAccountName,
                        ),
                    ],
                  ),
                ),
                trailing: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      movement.movementType == SupplierMovementType.payment
                          ? 'Pago'
                          : 'Deuda',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      movement.amountCop.toCOP,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color:
                            movement.movementType ==
                                SupplierMovementType.payment
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
