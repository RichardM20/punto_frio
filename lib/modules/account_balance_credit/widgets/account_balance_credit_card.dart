import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de resumen para una fila del historial de ingresos de saldo.
class AccountBalanceCreditCard extends StatelessWidget {
  const AccountBalanceCreditCard({super.key, required this.record});

  final AccountBalanceCreditRecord record;

  @override
  Widget build(BuildContext context) {
    final createdLabel = record.createdAt == null
        ? 'Fecha pendiente'
        : formatShortDateTime(record.createdAt!);
    final accountLabel = record.accountName ?? record.accountId;
    final typeLabel = record.accountTypeValue == null
        ? ''
        : ' · ${AccountType.fromValue(record.accountTypeValue!).displayName}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.add_circle_outline, color: Colors.green.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$accountLabel$typeLabel',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  record.amountCop.toCOP,
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Registrado por: ${record.performedByName}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              createdLabel,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              'Nota: ${record.note}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }
}
