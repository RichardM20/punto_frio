import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Aviso informativo al pie del formulario (balance del deudor tras confirmar).
class CreateDebtLimitReminderCard extends StatelessWidget {
  const CreateDebtLimitReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cs.primaryContainer.withValues(alpha: 0.22),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_rounded, color: AppDesignColors.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recordatorio de límites',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppDesignColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Los créditos nuevos se sumarán al balance total del deudor '
                    'una vez confirmados.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppDesignColors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
