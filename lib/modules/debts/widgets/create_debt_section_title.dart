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

  /// Estilo «etiqueta de sección» en mayúsculas (alineado a diseño tipo POS).
  final bool uppercaseTitle;

  @override
  Widget build(BuildContext context) {
    final titleText = uppercaseTitle ? title.toUpperCase() : title;
    final titleStyle = uppercaseTitle
        ? AppDesignTextStyles.semiboldInter12(AppDesignColors.onSurface)
            .copyWith(letterSpacing: 0.8, height: 16 / 12)
        : AppDesignTextStyles.semiboldInter16(AppDesignColors.onSurface);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titleText, style: titleStyle),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ).copyWith(height: 20 / 14),
        ),
      ],
    );
  }
}
