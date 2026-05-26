import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Título de bloque en formularios de deudas (título + subtítulo).
class CreateDebtSectionTitle extends StatelessWidget {
  const CreateDebtSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
    this.uppercaseTitle = false,
  });

  final String title;
  final String subtitle;

  /// Estilo “etiqueta de sección” en mayúsculas (alineado a diseño tipo POS).
  final bool uppercaseTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleText = uppercaseTitle ? title.toUpperCase() : title;
    final titleStyle = uppercaseTitle
        ? theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            fontSize: 12,
            height: 16 / 12,
            color: AppDesignColors.onSurface,
          )
        : theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titleText, style: titleStyle),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppDesignColors.onSurfaceVariant,
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
