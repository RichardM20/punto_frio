import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Línea de producto fiado persistida en detalle de deuda.
class DebtLineListTileCard extends StatelessWidget {
  const DebtLineListTileCard({super.key, required this.line});

  final DebtLineModel line;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(line.productNameSnapshot),
        subtitle: Text(
          '${line.unitType.label} · ${line.temperature.label} · cant. ${line.quantity}',
        ),
        trailing: Text(line.lineTotalCop.toCOP),
      ),
    );
  }
}
