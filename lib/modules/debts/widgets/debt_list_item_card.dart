import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Fila de deuda en el listado principal (Deudores).
class DebtListItemCard extends StatelessWidget {
  const DebtListItemCard({
    super.key,
    required this.debt,
    required this.onTap,
  });

  final DebtModel debt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = debt.status == DebtStatus.open;
    return Card(
      child: ListTile(
        title: Text(debt.debtorName),
        subtitle: Text(open ? 'Abierta' : 'Pagada'),
        trailing: Text(
          debt.remainingAmountCop.toCOP,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: open ? Colors.red.shade700 : Colors.green.shade700,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
