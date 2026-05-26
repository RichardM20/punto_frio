import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Subtítulo de fila: presentación, temperatura y referencia temporal de la deuda.
String debtDetailLineSubtitle(DebtLineModel line, DateTime debtCreatedAt) {
  return '${debtLineModelSubtitle(line)} · ${formatShortDateTime(debtCreatedAt)}';
}

/// Fila de producto fiado (miniatura + nombre + subtítulo + monto).
class DebtDetailProductLineTile extends StatelessWidget {
  const DebtDetailProductLineTile({
    super.key,
    required this.line,
    required this.subtitle,
  });

  final DebtLineModel line;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final title = '${line.productNameSnapshot} (X${line.quantity})';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppDesignColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ColoredBox(
              color: cs.surfaceContainerHigh,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: AppDesignColors.primary.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppDesignColors.onSurfaceVariant,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            line.lineTotalCop.toCOP,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
