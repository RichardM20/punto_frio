import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/services/sales_shortcut_local_storage.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_shortcut_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesStorage.instance.resetSharedPreferencesCacheForTest();
  });

  test('writeWeekly/readWeekly roundtrip', () async {
    final storage = SalesShortcutLocalStorage();
    const entries = [
      SaleShortcutEntry(
        productId: 'p1',
        productName: 'Cerveza',
        temperature: 'cold',
        salePresentationId: 'pres',
        presentationName: 'Unidad',
        score: 10,
      ),
    ];

    await storage.writeWeekly(
      userId: 'user-1',
      weekKey: '20260701',
      entries: entries,
    );

    final loaded = await storage.readWeekly('user-1', '20260701');
    expect(loaded, isNotNull);
    expect(loaded!.length, 1);
    expect(loaded.first.productId, 'p1');
    expect(loaded.first.score, 10);
  });

  test('readDaily returns null when missing', () async {
    final storage = SalesShortcutLocalStorage();
    final loaded = await storage.readDaily('user-1', '20260701');
    expect(loaded, isNull);
  });
}
