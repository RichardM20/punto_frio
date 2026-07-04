import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/auth/app_permission.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';
import 'package:punto_frio_donde_angel/core/utils/help/help_article_search.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_article.dart';
import 'package:punto_frio_donde_angel/modules/help/data/help_catalog.dart';

void main() {
  final ownerCaps = RoleCapabilities(
    AppRole.owner,
    grantedPermissions: AppPermission.fullPermissions(),
  );
  const assistantCaps = RoleCapabilities(AppRole.assistant);

  group('filterHelpArticles', () {
    test('query vacío devuelve todos los visibles para el rol', () {
      final owner = filterHelpArticles(
        query: '',
        articles: kHelpArticles,
        caps: ownerCaps,
      );
      final assistant = filterHelpArticles(
        query: '',
        articles: kHelpArticles,
        caps: assistantCaps,
      );

      expect(owner.length, greaterThan(assistant.length));
      expect(
        owner.any((a) => a.id == 'suppliers'),
        isTrue,
      );
      expect(
        assistant.any((a) => a.id == 'suppliers'),
        isFalse,
      );
    });

    test('encuentra Deudores por título y sinónimo deudor', () {
      final byTitle = filterHelpArticles(
        query: 'Deudores',
        articles: kHelpArticles,
        caps: ownerCaps,
      );
      expect(byTitle.first.id, 'debtors');

      final byKeyword = filterHelpArticles(
        query: 'deudor',
        articles: kHelpArticles,
        caps: ownerCaps,
      );
      expect(byKeyword.any((a) => a.id == 'debtors'), isTrue);
    });

    test('búsqueda insensible a mayúsculas y tildes', () {
      final hits = filterHelpArticles(
        query: 'DEUDORES',
        articles: kHelpArticles,
        caps: ownerCaps,
      );
      expect(hits.any((a) => a.id == 'debtors'), isTrue);
    });

    test('sin coincidencias devuelve lista vacía', () {
      final hits = filterHelpArticles(
        query: 'xyznoexiste123',
        articles: kHelpArticles,
        caps: ownerCaps,
      );
      expect(hits, isEmpty);
    });

    test('prioriza título sobre cuerpo', () {
      final hits = filterHelpArticles(
        query: 'ventas',
        articles: kHelpArticles,
        caps: ownerCaps,
      );
      expect(hits.first.category, HelpCategory.sales);
    });

    test('filtra por categoría Fiados', () {
      final hits = filterHelpArticles(
        query: '',
        articles: kHelpArticles,
        caps: ownerCaps,
        category: HelpCategory.debts,
      );
      expect(hits, isNotEmpty);
      expect(hits.every((a) => a.category == HelpCategory.debts), isTrue);
    });

    test('categoría y búsqueda se combinan', () {
      final hits = filterHelpArticles(
        query: 'abono',
        articles: kHelpArticles,
        caps: ownerCaps,
        category: HelpCategory.debts,
      );
      expect(hits.every((a) => a.category == HelpCategory.debts), isTrue);
      expect(hits.any((a) => a.id == 'debt_payments'), isTrue);
    });
  });
}
