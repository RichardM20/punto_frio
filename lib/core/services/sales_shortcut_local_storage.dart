import 'dart:convert';

import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_shortcut_entry.dart';

/// Cache local de atajos de venta (prioridad sobre Firestore).
class SalesShortcutLocalStorage {
  SalesShortcutLocalStorage({PreferencesStorage? preferences})
    : _preferences = preferences ?? PreferencesStorage.instance;

  final PreferencesStorage _preferences;

  static String weeklyKey(String userId, String weekKey) =>
      'sales_shortcuts_weekly_${userId}_$weekKey';

  static String dailyKey(String userId, String dayKey) =>
      'sales_shortcuts_daily_${userId}_$dayKey';

  Future<List<SaleShortcutEntry>?> readWeekly(
    String userId,
    String weekKey,
  ) async {
    return _readEntries(weeklyKey(userId, weekKey));
  }

  Future<List<SaleShortcutEntry>?> readDaily(String userId, String dayKey) async {
    return _readEntries(dailyKey(userId, dayKey));
  }

  Future<void> writeWeekly({
    required String userId,
    required String weekKey,
    required List<SaleShortcutEntry> entries,
  }) async {
    await _writeEntries(weeklyKey(userId, weekKey), entries);
  }

  Future<void> writeDaily({
    required String userId,
    required String dayKey,
    required List<SaleShortcutEntry> entries,
  }) async {
    await _writeEntries(dailyKey(userId, dayKey), entries);
  }

  Future<List<SaleShortcutEntry>?> _readEntries(String key) async {
    final raw = await _preferences.readString(key);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((e) => SaleShortcutEntry.tryFromMap(Map<String, dynamic>.from(e)))
          .whereType<SaleShortcutEntry>()
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeEntries(String key, List<SaleShortcutEntry> entries) async {
    final payload = jsonEncode(entries.map((e) => e.toMap()).toList());
    await _preferences.writeString(key, payload);
  }
}
