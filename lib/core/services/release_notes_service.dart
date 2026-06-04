import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';
import 'package:punto_frio_donde_angel/core/services/logger_service.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/utils/app/app_version_utils.dart';

/// Novedades: catálogo embebido, modal una vez por `X.Y.Z+build` (SharedPreferences).
class ReleaseNotesService {
  ReleaseNotesService({
    PreferencesStorage? preferences,
    Future<String> Function()? versionKeyProvider,
  })  : _preferences = preferences ?? PreferencesStorage.instance,
        _versionKeyProvider = versionKeyProvider ?? AppVersionUtils.getVersionKey;

  final PreferencesStorage _preferences;
  final Future<String> Function() _versionKeyProvider;

  static final ReleaseNotesService instance = ReleaseNotesService();

  /// Evita reconsultar prefs si ya se confirmó en esta ejecución.
  String? _acknowledgedVersionKeyInSession;

  /// `true` si hay catálogo para la versión instalada y el usuario no la confirmó aún.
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
    if (_acknowledgedVersionKeyInSession == versionKey) return false;

    final seen = await _preferences.getLastSeenReleaseNotesVersion();
    return seen != versionKey;
  }

  /// Notas de la versión instalada, o `null` si no hay catálogo.
  Future<AppReleaseNote?> releaseNotesForCurrentVersion() async {
    final versionKey = await _versionKeyProvider();
    return AppReleaseNotes.forVersionKey(versionKey);
  }

  /// Marca las novedades de la versión actual como vistas (persiste en dispositivo).
  Future<void> markReleaseNotesSeen() async {
    final versionKey = await _versionKeyProvider();
    _acknowledgedVersionKeyInSession = versionKey;
    await _preferences.setLastSeenReleaseNotesVersion(versionKey);
  }
}
