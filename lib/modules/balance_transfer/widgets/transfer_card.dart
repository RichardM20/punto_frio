import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de resumen para una fila del historial de transferencias.
class TransferCard extends StatelessWidget {
  const TransferCard({super.key, required this.transfer});

  final BalanceTransferRecord transfer;

  @override
  Widget build(BuildContext context) {
    final createdLabel = transfer.createdAt == null
        ? 'Fecha pendiente'
        : formatShortDateTime(transfer.createdAt!);
    final fromLabel = transfer.fromAccountName ?? transfer.fromAccountId;
    final toLabel = transfer.toAccountName ?? transfer.toAccountId;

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
                Icon(Icons.swap_horiz, color: AppDesignColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$fromLabel -> $toLabel',
                    style: AppDesignTextStyles.boldInter14(),
                  ),
                ),
                Text(
                  transfer.amountCop.toCOP,
                  style: AppDesignTextStyles.boldInter14(
                    AppDesignColors.onSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Registrado por: ${transfer.performedByName}',
              style: AppDesignTextStyles.regularInter13(),
            ),
            const SizedBox(height: 4),
            Text(
              createdLabel,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
            if (transfer.note != null) ...[
              const SizedBox(height: 8),
              Text(
                'Nota: ${transfer.note}',
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceStrong,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
