import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Lista visual de movimientos (abonos o deudas) en detalle de proveedor.
class SupplierMovementSection extends StatelessWidget {
  const SupplierMovementSection({super.key, required this.movements});

  final List<SupplierBalanceMovementModel> movements;

  @override
  Widget build(BuildContext context) {
    if (movements.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('Sin registros para este periodo.'),
      );
    }
    return Column(
      children: movements
          .map(
            (movement) => Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                title: Text(movement.amountCop.toCOP),
                subtitle: Text(movement.note),
                trailing: Text(formatShortDateTime(movement.movementDate)),
              ),
            ),
          )
          .toList(),
    );
  }
}
