import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de decisión de reinversión en historial.
class OwnerProfitReinvestCard extends StatelessWidget {
  const OwnerProfitReinvestCard({super.key, required this.record});

  final OwnerProfitReinvestDecisionRecord record;

  @override
  Widget build(BuildContext context) {
    final stamp = record.createdAt != null
        ? formatShortDateTime(record.createdAt!)
        : '—';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Reinversión · ${record.calendarMonthKey}',
                    style: AppDesignTextStyles.boldInter14(),
                  ),
                ),
                Text(
                  record.suggestedAmountCop.toCOP,
                  style: AppDesignTextStyles.semiboldInter12(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Text(
              'Sin débito en cuenta · $stamp',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            Text(
              'Por ${record.performedByName}',
              style: AppDesignTextStyles.regularInter12(),
            ),
            if (record.note != null)
              Text(
                record.note!,
                style: AppDesignTextStyles.regularInter12().copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
