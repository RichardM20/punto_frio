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
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                Icon(Icons.inbox_outlined, color: cs.outline, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sin registros para este periodo.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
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
                title: Text(
                  movement.amountCop.toCOP,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    movement.movementType == SupplierMovementType.payment &&
                            movement.financialAccountName.isNotEmpty
                        ? '${movement.note}\nCuenta: ${movement.financialAccountName}'
                        : movement.note,
                  ),
                ),
                trailing: Text(
                  formatShortDateTime(movement.movementDate),
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
