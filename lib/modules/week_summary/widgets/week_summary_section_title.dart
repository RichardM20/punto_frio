import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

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
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppDesignColors.primaryExtraLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: AppDesignColors.primary),
                ),
              Expanded(
                child: Text(
                  title,
                  style: AppDesignTextStyles.boldManrope18(
                    AppDesignColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty)
            Text(
              subtitle!,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceMuted,
              ).copyWith(height: 1.3),
            ),
        ],
      ),
    );
  }
}
