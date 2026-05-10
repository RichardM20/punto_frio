import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';

/// Persistencia local segura de la sesión básica (uid y nombre) del usuario.
///
/// Se implementa como singleton para que cualquier capa pueda leer el mismo
/// estado en memoria sin reinstanciar almacenamiento.
class UserSessionStorageService {
  static const _userIdKey = 'session_user_id';
  static const _userNameKey = 'session_user_name';

  static final UserSessionStorageService instance =
      UserSessionStorageService._internal();

  UserSessionStorageService._internal({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;

  String _userId = '';
  String _userName = '';

  /// `uid` almacenado en caché de memoria.
  String get userId => _userId;

  /// Nombre del usuario almacenado en caché de memoria.
  String get userName => _userName;

  /// Carga del storage seguro la sesión persistida y actualiza caché en memoria.
  Future<void> loadFromStorage() async {
    _userId = (await _secureStorage.read(key: _userIdKey) ?? '').trim();
    _userName = (await _secureStorage.read(key: _userNameKey) ?? '').trim();

    final isinstalled = PreferencesStorage.instance.isInstallApp;
    if (isinstalled) {
      await clear();
    }
  }

  /// Guarda `userId` y `userName` en storage seguro y caché en memoria.
  Future<void> saveSessionUser({
    required String userId,
    required String userName,
  }) async {
    final normalizedUserId = userId.trim();
    final normalizedUserName = userName.trim();
    _userId = normalizedUserId;
    _userName = normalizedUserName;

    await PreferencesStorage.instance.setInstallApp(false);
    await _secureStorage.write(key: _userIdKey, value: normalizedUserId);
    await _secureStorage.write(key: _userNameKey, value: normalizedUserName);
  }

  /// Elimina la sesión local del storage seguro y limpia caché en memoria.
  Future<void> clear() async {
    _userId = '';
    _userName = '';
    PreferencesStorage.instance.clear();
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _userNameKey);
  }
}
