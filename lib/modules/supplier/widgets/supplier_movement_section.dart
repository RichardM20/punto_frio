import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Lista visual de movimientos (abonos o deudas) en detalle de proveedor.
class SupplierMovementSection extends StatelessWidget {
  const SupplierMovementSection({super.key, required this.movements});

  final List<SupplierBalanceMovementModel> movements;

  @override
  Widget build(BuildContext context) {
    if (movements.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppDesignColors.surfaceContainerLow.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppDesignColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  color: AppDesignColors.outline,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sin registros para este periodo.',
                    style: AppDesignTextStyles.regularInter14(),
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
                      ? AppDesignColors.success
                      : AppDesignColors.error,
                ),
                title: Text(
                  formatShortDateWithDayNameEs(movement.movementDate),
                  style: AppDesignTextStyles.boldInter14(),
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
                      style: AppDesignTextStyles.boldInter14(),
                    ),
                    Text(
                      movement.amountCop.toCOP,
                      style: AppDesignTextStyles.boldInter16(
                        movement.movementType == SupplierMovementType.payment
                            ? AppDesignColors.success
                            : AppDesignColors.error,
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
