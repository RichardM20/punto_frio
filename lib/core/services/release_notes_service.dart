import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';
import 'package:punto_frio_donde_angel/core/release_notes/stored_release_note.dart';
import 'package:punto_frio_donde_angel/core/services/logger_service.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/services/release_notes_local_storage.dart';
import 'package:punto_frio_donde_angel/core/utils/app/app_version_utils.dart';

/// Decide si mostrar novedades de versión, persiste confirmación e historial local.
class ReleaseNotesService {
  ReleaseNotesService({
    PreferencesStorage? preferences,
    ReleaseNotesLocalStorage? localStorage,
    Future<String> Function()? versionKeyProvider,
  })  : _preferences = preferences ?? PreferencesStorage.instance,
        _localStorage = localStorage ?? ReleaseNotesLocalStorage(),
        _versionKeyProvider = versionKeyProvider ?? AppVersionUtils.getVersionKey;

  final PreferencesStorage _preferences;
  final ReleaseNotesLocalStorage _localStorage;
  final Future<String> Function() _versionKeyProvider;

  static final ReleaseNotesService instance = ReleaseNotesService();

  /// `true` si hay notas para la versión instalada y el usuario aún no las confirmó.
  Future<bool> shouldShowReleaseNotes() async {
    final versionKey = await _versionKeyProvider();
    final note = AppReleaseNotes.forVersionKey(versionKey);
    if (note == null) {
      LoggerService.debug(
        'ReleaseNotesService',
        'Sin notas en catálogo para versión $versionKey (no se muestra modal)',
      );
      return false;
    }
    final seen = await _preferences.getLastSeenReleaseNotesVersion();
    return seen != versionKey;
  }

  /// Notas de la versión instalada, o `null` si no hay catálogo.
  Future<AppReleaseNote?> releaseNotesForCurrentVersion() async {
    final versionKey = await _versionKeyProvider();
    return AppReleaseNotes.forVersionKey(versionKey);
  }

  /// Historial local guardado en el dispositivo (más reciente primero).
  Future<List<StoredReleaseNote>> localHistory() => _localStorage.loadAll();

  /// Marca las novedades de la versión actual como vistas (tras «Entendido»).
  Future<void> markReleaseNotesSeen() async {
    final versionKey = await _versionKeyProvider();
    await _preferences.setLastSeenReleaseNotesVersion(versionKey);
    final note = AppReleaseNotes.forVersionKey(versionKey);
    if (note != null) {
      await _localStorage.saveFromAppNote(note);
    }
  }
}
