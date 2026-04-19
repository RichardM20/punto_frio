import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Línea de producto fiado en detalle: reutiliza [DocumentLineDetailCard].
class DebtLineListTileCard extends StatelessWidget {
  const DebtLineListTileCard({super.key, required this.line});

  final DebtLineModel line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta =
        '${line.unitType.label} · ${line.temperature.label} · Cant. ${line.quantity} · ${line.unitPriceCop.toCOP}/u';

    return DocumentLineDetailCard(
      productName: line.productNameSnapshot,
      metaLine: meta,
      amountCopFormatted: line.lineTotalCop.toCOP,
      amountColor: theme.colorScheme.primary,
    );
  }
}
