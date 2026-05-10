import 'package:shared_preferences/shared_preferences.dart';

/// Persistencia local simple basada en [SharedPreferences].
///
/// Mantiene en memoria el flag [installApp] y permite leer/escribir su valor.
class PreferencesStorage {
  static const String installApp = 'install_app';
  static final PreferencesStorage instance = PreferencesStorage._internal();

  factory PreferencesStorage() => instance;

  PreferencesStorage._internal();

  Future<void> init() async {
    _sharedPreferences ??= await SharedPreferences.getInstance();
  }

  SharedPreferences? _sharedPreferences;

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
}
