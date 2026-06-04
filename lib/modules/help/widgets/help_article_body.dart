import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Párrafos del cuerpo de un artículo de ayuda.
class HelpArticleBody extends StatelessWidget {
  const HelpArticleBody({super.key, required this.paragraphs});

  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final p in paragraphs)
          Text(
            p,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurface,
            ),
          ),
      ],
    );
  }
}
