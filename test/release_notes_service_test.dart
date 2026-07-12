import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';
import 'package:punto_frio_donde_angel/core/release_notes/release_notes_version_sort.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/services/release_notes_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const versionKey = '2.2.1+25';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesStorage.instance.resetSharedPreferencesCacheForTest();
  });

  ReleaseNotesService serviceWithVersion(String key) {
    return ReleaseNotesService(
      preferences: PreferencesStorage.instance,
      versionKeyProvider: () async => key,
    );
  }

  test('shouldShowReleaseNotes true when unseen and catalog has entry', () async {
    final service = serviceWithVersion(versionKey);
    expect(await service.shouldShowReleaseNotes(), isTrue);
    expect(
      await service.releaseNotesForCurrentVersion(),
      isA<AppReleaseNote>(),
    );
  });

  test('shouldShowReleaseNotes false after markReleaseNotesSeen', () async {
    final service = serviceWithVersion(versionKey);
    await service.markReleaseNotesSeen();
    expect(await service.shouldShowReleaseNotes(), isFalse);
  });

  test('shouldShowReleaseNotes false when version has no catalog entry', () async {
    final service = serviceWithVersion('9.9.9+99');
    expect(await service.shouldShowReleaseNotes(), isFalse);
    expect(await service.releaseNotesForCurrentVersion(), isNull);
  });

  test('markReleaseNotesSeen persists version key in preferences', () async {
    final service = serviceWithVersion(versionKey);
    await service.markReleaseNotesSeen();
    final stored = await PreferencesStorage.instance
        .getLastSeenReleaseNotesVersion();
    expect(stored, versionKey);
  });

  test('catalogSortedDesc includes all catalog entries newest first', () {
    final notes = AppReleaseNotes.catalogSortedDesc;
    expect(notes.length, greaterThanOrEqualTo(5));
    expect(notes.first.versionKey, '2.8.3+39');
    expect(notes.last.versionKey, '2.0.0+20');
    for (var i = 0; i < notes.length - 1; i++) {
      expect(
        compareReleaseVersionKeysDesc(
          notes[i].versionKey,
          notes[i + 1].versionKey,
        ),
        lessThanOrEqualTo(0),
      );
    }
  });
}
