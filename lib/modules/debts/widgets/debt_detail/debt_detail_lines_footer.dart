import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Resumen numérico bajo la lista de líneas.
class DebtDetailLinesFooter extends StatelessWidget {
  const DebtDetailLinesFooter({
    super.key,
    required this.lineCount,
    required this.totalCop,
  });

  final int lineCount;
  final int totalCop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$lineCount ${lineCount == 1 ? 'línea' : 'líneas'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          'Total líneas: ${totalCop.toCOP}',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
