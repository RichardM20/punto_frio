import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_search_text.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_article.dart';

/// Resultado de búsqueda con puntuación para ordenar.
class HelpArticleSearchHit {
  const HelpArticleSearchHit({required this.article, required this.score});

  final HelpArticle article;
  final int score;
}

const int _kMinKeywordLengthForReverseMatch = 3;

int _scoreHelpArticle(HelpArticle article, String foldedQuery) {
  if (foldedQuery.isEmpty) return 1;

  final foldedTitle = foldSpanishSearch(article.title);
  if (foldedTitle.contains(foldedQuery)) return 3;

  for (final raw in article.keywords) {
    final kw = foldSpanishSearch(raw);
    if (kw.contains(foldedQuery)) return 2;
    if (foldedQuery.length >= _kMinKeywordLengthForReverseMatch &&
        foldedQuery.contains(kw) &&
        kw.length >= _kMinKeywordLengthForReverseMatch) {
      return 2;
    }
  }

  final foldedSummary = foldSpanishSearch(article.summary);
  if (foldedSummary.contains(foldedQuery)) return 1;

  for (final p in article.bodyParagraphs) {
    if (foldedSpanishSearchParagraph(p).contains(foldedQuery)) return 1;
  }

  return 0;
}

String foldedSpanishSearchParagraph(String p) => foldSpanishSearch(p);

/// Categorías que tienen al menos un artículo visible para [caps].
List<HelpCategory> helpCategoriesWithVisibleArticles({
  required List<HelpArticle> articles,
  required RoleCapabilities caps,
}) {
  final seen = <HelpCategory>{};
  for (final article in articles) {
    if (isHelpArticleVisible(article, caps)) {
      seen.add(article.category);
    }
  }
  return HelpCategory.values.where(seen.contains).toList(growable: false);
}

/// Filtra y ordena artículos visibles para [caps] según [query] y [category].
List<HelpArticle> filterHelpArticles({
  required String query,
  required List<HelpArticle> articles,
  required RoleCapabilities caps,
  HelpCategory? category,
}) {
  var visible =
      articles.where((a) => isHelpArticleVisible(a, caps)).toList();
  if (category != null) {
    visible = visible.where((a) => a.category == category).toList();
  }
  final foldedQuery = foldSpanishSearch(query.trim());

  if (foldedQuery.isEmpty) {
    return visible;
  }

  final hits = <HelpArticleSearchHit>[];
  for (final article in visible) {
    final score = _scoreHelpArticle(article, foldedQuery);
    if (score > 0) {
      hits.add(HelpArticleSearchHit(article: article, score: score));
    }
  }

  hits.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    return a.article.title.compareTo(b.article.title);
  });

  return hits.map((h) => h.article).toList(growable: false);
}
