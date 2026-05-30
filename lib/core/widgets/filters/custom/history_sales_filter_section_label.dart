import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Etiqueta de sección en mayúsculas (PERIODO, CATEGORÍAS).
class HistorySalesFilterSectionLabel extends StatelessWidget {
  const HistorySalesFilterSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppDesignTextStyles.semiboldInter12(
        AppDesignColors.onSurfaceVariant,
      ).copyWith(letterSpacing: 0.6),
    );
  }
}
