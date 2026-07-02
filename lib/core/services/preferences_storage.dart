import 'package:shared_preferences/shared_preferences.dart';

/// Persistencia local simple basada en [SharedPreferences].
///
/// Mantiene en memoria el flag [installApp] y permite leer/escribir su valor.
class PreferencesStorage {
  static const String installApp = 'install_app';

  /// Última clave `X.Y.Z+build` cuyas novedades el usuario confirmó con «Entendido».
  static const String lastSeenReleaseNotesVersion =
      'last_seen_release_notes_version';

  /// Clave de versión en la que el dueño completó la migración forzada de productos.
  static const String completedLegacyProductMigrationVersion =
      'completed_legacy_product_migration_version';

  static final PreferencesStorage instance = PreferencesStorage._internal();

  factory PreferencesStorage() => instance;

  PreferencesStorage._internal();

  Future<void> init() async {
    _sharedPreferences ??= await SharedPreferences.getInstance();
  }

  SharedPreferences? _sharedPreferences;

  /// Solo tests: fuerza nueva lectura de [SharedPreferences] tras mock.
  void resetSharedPreferencesCacheForTest() {
    _sharedPreferences = null;
  }

  bool _installApp = true;

  /// Estado actual del indicador de instalación.
  /// true: la app no se ha instalado y se debe mostrar el login
  /// false: la app se ha instalado y se debe mostrar el home
  bool get isInstallApp => _installApp;

  /// Carga desde storage el valor de [installApp] y actualiza caché local.
  Future<void> loadFromStorage() async {
    await init();
    _installApp = _sharedPreferences!.getBool(installApp) ?? true;
  }

  /// Guarda en local el valor de [installApp] como booleano.
  Future<void> setInstallApp(bool value) async {
    await init();
    _installApp = value;
    await _sharedPreferences!.setBool(installApp, value);
  }

  /// Elimina la preferencia [installApp] del dispositivo.
  Future<void> clear() async {
    await init();
    _installApp = true;
    await _sharedPreferences!.remove(installApp);
  }

  /// Clave de versión cuyas novedades ya vio el usuario, o `null`.
  Future<String?> getLastSeenReleaseNotesVersion() async {
    await init();
    return _sharedPreferences!.getString(lastSeenReleaseNotesVersion);
  }

  /// Persiste la clave tras confirmar el modal de novedades (móvil y web).
  Future<void> setLastSeenReleaseNotesVersion(String versionKey) async {
    await init();
    await _sharedPreferences!.setString(
      lastSeenReleaseNotesVersion,
      versionKey.trim(),
    );
  }

  /// Versión en la que el dueño ya ejecutó la migración forzada de productos.
  Future<String?> getCompletedLegacyProductMigrationVersion() async {
    await init();
    return _sharedPreferences!.getString(completedLegacyProductMigrationVersion);
  }

  /// Marca la migración forzada como completada para [versionKey].
  Future<void> setCompletedLegacyProductMigrationVersion(String versionKey) async {
    await init();
    await _sharedPreferences!.setString(
      completedLegacyProductMigrationVersion,
      versionKey.trim(),
    );
  }

  /// Lee un valor string genérico de prefs.
  Future<String?> readString(String key) async {
    await init();
    return _sharedPreferences!.getString(key);
  }

  /// Escribe un valor string genérico en prefs.
  Future<void> writeString(String key, String value) async {
    await init();
    await _sharedPreferences!.setString(key, value);
  }
}
