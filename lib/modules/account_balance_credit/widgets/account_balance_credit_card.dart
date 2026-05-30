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
                Icon(
                  Icons.add_circle_outline,
                  color: AppDesignColors.onSuccess,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$accountLabel$typeLabel',
                    style: AppDesignTextStyles.boldInter14(),
                  ),
                ),
                Text(
                  record.amountCop.toCOP,
                  style: AppDesignTextStyles.boldInter14(
                    AppDesignColors.onSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Registrado por: ${record.performedByName}',
              style: AppDesignTextStyles.regularInter13(),
            ),
            const SizedBox(height: 4),
            Text(
              createdLabel,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Nota: ${record.note}',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceStrong,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
