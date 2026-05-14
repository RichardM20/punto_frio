import 'package:flutter/material.dart';

/// Título de bloque con icono opcional (reparto sugerido en roadmap / mockups).
class WeekSummarySectionTitle extends StatelessWidget {
  const WeekSummarySectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 8,
            children: [
              if (icon != null)
                ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: 22,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty)
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
        ],
      ),
    );
  }
}
