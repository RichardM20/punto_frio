import 'dart:convert';

import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';
import 'package:punto_frio_donde_angel/core/release_notes/release_notes_version_sort.dart';
import 'package:punto_frio_donde_angel/core/release_notes/stored_release_note.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';

/// Historial local de novedades por versión (JSON en SharedPreferences).
class ReleaseNotesLocalStorage {
  ReleaseNotesLocalStorage({PreferencesStorage? preferences})
      : _preferences = preferences ?? PreferencesStorage.instance;

  static const String storageKey = 'release_notes_local_history';

  final PreferencesStorage _preferences;

  /// Todas las notas guardadas, más recientes primero.
  Future<List<StoredReleaseNote>> loadAll() async {
    final raw = await _preferences.readString(storageKey);
    if (raw == null || raw.trim().isEmpty) return const [];

    final decoded = jsonDecode(raw);
    if (decoded is! List<dynamic>) return const [];

    final notes = <StoredReleaseNote>[
      for (final entry in decoded)
        if (entry is Map<String, dynamic>)
          StoredReleaseNote.fromJson(entry)
        else if (entry is Map)
          StoredReleaseNote.fromJson(Map<String, dynamic>.from(entry)),
    ].where((n) => n.versionKey.isNotEmpty).toList();

    notes.sort(
      (a, b) => compareReleaseVersionKeysDesc(a.versionKey, b.versionKey),
    );
    return notes;
  }

  /// Guarda [note] si aún no existe una entrada con la misma [versionKey].
  Future<void> saveIfAbsent(StoredReleaseNote note) async {
    if (note.versionKey.trim().isEmpty) return;
    final current = await loadAll();
    if (current.any((n) => n.versionKey == note.versionKey)) return;

    final next = [...current, note]
      ..sort(
        (a, b) => compareReleaseVersionKeysDesc(a.versionKey, b.versionKey),
      );
    await _persist(next);
  }

  /// Persiste una nota del catálogo embebido si no existe localmente.
  Future<void> saveFromAppNote(AppReleaseNote note) {
    return saveIfAbsent(StoredReleaseNote.fromAppReleaseNote(note));
  }

  Future<void> _persist(List<StoredReleaseNote> notes) async {
    final encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
    await _preferences.writeString(storageKey, encoded);
  }
}
