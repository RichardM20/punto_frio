import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';
import 'package:punto_frio_donde_angel/core/release_notes/release_notes_version_sort.dart';
import 'package:punto_frio_donde_angel/core/release_notes/stored_release_note.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/services/release_notes_local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const versionKey225 = '2.2.1+25';
  const versionKey224 = '2.2.0+30';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesStorage.instance.resetSharedPreferencesCacheForTest();
  });

  ReleaseNotesLocalStorage storage() {
    return ReleaseNotesLocalStorage(preferences: PreferencesStorage.instance);
  }

  StoredReleaseNote noteFor(String key) {
    return StoredReleaseNote(
      versionKey: key,
      title: 'Novedades $key',
      items: const ['Item'],
      savedAt: DateTime.utc(2026, 6, 1),
    );
  }

  test('saveIfAbsent does not duplicate same versionKey', () async {
    final local = storage();
    await local.saveIfAbsent(noteFor(versionKey225));
    await local.saveIfAbsent(noteFor(versionKey225));
    final all = await local.loadAll();
    expect(all.length, 1);
    expect(all.single.versionKey, versionKey225);
  });

  test('saveFromAppNote persists catalog note', () async {
    final note = AppReleaseNotes.forVersionKey(versionKey225);
    expect(note, isNotNull);
    await storage().saveFromAppNote(note!);
    final all = await storage().loadAll();
    expect(all.single.title, note.title);
    expect(all.single.items, note.items);
  });

  test('loadAll sorts newest version first', () async {
    final local = storage();
    await local.saveIfAbsent(noteFor(versionKey224));
    await local.saveIfAbsent(noteFor(versionKey225));
    final keys = (await local.loadAll()).map((n) => n.versionKey).toList();
    expect(keys, [versionKey225, versionKey224]);
  });

  test('compareReleaseVersionKeysDesc orders semver and build', () {
    expect(compareReleaseVersionKeysDesc('2.2.1+25', '2.2.0+30'), lessThan(0));
    expect(compareReleaseVersionKeysDesc('2.2.0+30', '2.2.0+10'), lessThan(0));
  });
}
