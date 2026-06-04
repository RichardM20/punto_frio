import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_article.dart';
import 'package:punto_frio_donde_angel/modules/help/widgets/help_article_body.dart';
import 'package:punto_frio_donde_angel/modules/help/widgets/help_article_illustration.dart';

/// Tarjeta expandible de un artículo de ayuda.
class HelpArticleCard extends StatelessWidget {
  const HelpArticleCard({
    super.key,
    required this.article,
    required this.initiallyExpanded,
  });

  final HelpArticle article;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return ExpandableSectionCard(
      icon: article.category.icon,
      title: article.title,
      showFooterButton: false,
      initiallyExpanded: initiallyExpanded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            article.summary,
            style: AppDesignTextStyles.semiboldInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          if (article.hasIllustration)
            HelpArticleIllustration(
              assetPath: article.illustrationAsset!,
              caption: article.illustrationCaption,
            ),
          HelpArticleBody(paragraphs: article.bodyParagraphs),
        ],
      ),
    );
  }
}
