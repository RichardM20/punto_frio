import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sales_shortcut_period_keys.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_shortcut_entry.dart';

void main() {
  group('salesShortcutPeriodKeys', () {
    test('dayKey formats yyyyMMdd', () {
      final key = salesShortcutDayKey(DateTime(2026, 7, 1, 15, 30));
      expect(key, '20260701');
    });

    test('weekKey uses monday of anchor week', () {
      // Wednesday 2026-07-01 → Monday 2026-06-29
      final key = salesShortcutWeekKey(DateTime(2026, 7, 1));
      expect(key, '20260629');
    });

    test('weekRange is seven days from monday', () {
      final (start, end) = salesShortcutWeekRange(DateTime(2026, 7, 1));
      expect(start, DateTime(2026, 6, 29));
      expect(end, DateTime(2026, 7, 6));
    });
  });

  group('SaleShortcutEntry', () {
    test('lineKey uses product presentation and temperature', () {
      const entry = SaleShortcutEntry(
        productId: 'p1',
        productName: 'Poker',
        temperature: 'fria',
        salePresentationId: 'pres-6',
        presentationName: 'Sixpack',
      );
      expect(entry.lineKey, 'p1|pres-6|fria');
      expect(entry.chipLabel, 'Poker · Sixpack');
    });

    test('toMap/tryFromMap roundtrip', () {
      const entry = SaleShortcutEntry(
        productId: 'p1',
        productName: 'Agua',
        temperature: 'Caliente',
        salePresentationId: 'pres-1',
        score: 12,
      );
      final restored = SaleShortcutEntry.tryFromMap(entry.toMap());
      expect(restored, isNotNull);
      expect(restored!.productId, entry.productId);
      expect(restored.score, 12);
    });

    test('tryFromMap returns null without sale_presentation_id', () {
      expect(
        SaleShortcutEntry.tryFromMap({
          'product_id': 'p1',
          'product_name': 'X',
          'temperature': 'fria',
        }),
        isNull,
      );
    });
  });
}
