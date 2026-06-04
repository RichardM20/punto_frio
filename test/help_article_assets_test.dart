import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('cada illustrationAsset del catálogo existe en el bundle', () async {
    for (final article in kHelpArticles) {
      if (!article.hasIllustration) continue;

      await expectLater(
        rootBundle.load(article.illustrationAsset!),
        completes,
        reason: 'Falta asset: ${article.illustrationAsset} (${article.id})',
      );
    }
  });
}
