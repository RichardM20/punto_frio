import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';

/// Persistencia local segura de la sesión básica (uid, nombre y rol) del usuario.
///
/// Se implementa como singleton para que cualquier capa pueda leer el mismo
/// estado en memoria sin reinstanciar almacenamiento.
///
/// - [userId]: uid de Firebase Auth (quién inició sesión).
/// - [businessUserId]: tenant de negocio (`user_id` en Firestore operativo).
class UserSessionStorageService {
  static const _userIdKey = 'session_user_id';
  static const _userNameKey = 'session_user_name';
  static const _userRoleKey = 'session_user_role';
  static const _ownerUserIdKey = 'session_owner_user_id';
  static const _defaultOperatingCashAccountIdKey =
      'session_default_operating_cash_account_id';
  static const _permissionsKey = 'session_permissions_json';

  static final UserSessionStorageService instance =
      UserSessionStorageService._internal();

  UserSessionStorageService._internal({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;

  String _userId = '';
  String _userName = '';
  AppRole? _role;
  String _ownerUserId = '';
  String _defaultOperatingCashAccountId = '';
  Map<String, bool> _permissions = const {};

  /// `uid` de Auth almacenado en caché de memoria.
  String get userId => _userId;

  /// Nombre del usuario almacenado en caché de memoria.
  String get userName => _userName;

  /// Rol activo en sesión (`null` si no se resolvió aún).
  AppRole? get role => _role;

  /// Dueño del negocio (solo ayudantes; vacío si es dueño).
  String get ownerUserId => _ownerUserId;

  /// Caja menor asignada al ayudante para cobros en efectivo.
  String get defaultOperatingCashAccountId => _defaultOperatingCashAccountId;

  /// Permisos granulares del usuario en sesión (vacío si es dueño sin mapa).
  Map<String, bool> get permissions => Map.unmodifiable(_permissions);

  /// Tenant para consultas y escrituras en Firestore (productos, ventas, etc.).
  String get businessUserId {
    if (_role == AppRole.assistant) {
      return _ownerUserId.trim();
    }
    return _userId.trim();
  }

  /// Valida que un ayudante tenga dueño vinculado antes de operar el negocio.
  void validateBusinessContext() {
    if (_role == AppRole.assistant && businessUserId.isEmpty) {
      throw const ValidationFailure(
        'Perfil de ayudante incompleto. Contacta al dueño del negocio.',
      );
    }
  }

  /// Carga del storage seguro la sesión persistida y actualiza caché en memoria.
  Future<void> loadFromStorage() async {
    _userId = (await _secureStorage.read(key: _userIdKey) ?? '').trim();
    _userName = (await _secureStorage.read(key: _userNameKey) ?? '').trim();
    _ownerUserId =
        (await _secureStorage.read(key: _ownerUserIdKey) ?? '').trim();
    _defaultOperatingCashAccountId =
        (await _secureStorage.read(key: _defaultOperatingCashAccountIdKey) ??
                '')
            .trim();
    _permissions = _decodePermissions(
      await _secureStorage.read(key: _permissionsKey),
    );
    _role = AppRoleFirestore.fromFirestoreValue(
      await _secureStorage.read(key: _userRoleKey),
    );

    // Cuentas creadas antes del módulo de roles: sesión con uid pero sin rol guardado.
    if (_userId.isNotEmpty && _role == null) {
      _role = AppRole.owner;
      await _secureStorage.write(
        key: _userRoleKey,
        value: AppRoleFirestore.toFirestoreValue(AppRole.owner),
      );
    }

    final isinstalled = PreferencesStorage.instance.isInstallApp;
    if (isinstalled) {
      await clear();
    }
  }

  /// Guarda sesión en storage seguro y caché en memoria.
  Future<void> saveSessionUser({
    required String userId,
    required String userName,
    required AppRole role,
    String ownerUserId = '',
    String? defaultOperatingCashAccountId,
    Map<String, bool> permissions = const {},
  }) async {
    final normalizedUserId = userId.trim();
    final normalizedUserName = userName.trim();
    final normalizedOwner = ownerUserId.trim();
    final normalizedCashId = (defaultOperatingCashAccountId ?? '').trim();
    _userId = normalizedUserId;
    _userName = normalizedUserName;
    _role = role;
    _ownerUserId = role == AppRole.assistant ? normalizedOwner : '';
    _defaultOperatingCashAccountId =
        role == AppRole.assistant ? normalizedCashId : '';
    _permissions = role == AppRole.assistant
        ? Map<String, bool>.from(permissions)
        : const {};

    await PreferencesStorage.instance.setInstallApp(false);
    await _secureStorage.write(key: _userIdKey, value: normalizedUserId);
    await _secureStorage.write(key: _userNameKey, value: normalizedUserName);
    await _secureStorage.write(
      key: _userRoleKey,
      value: AppRoleFirestore.toFirestoreValue(role),
    );
    if (_ownerUserId.isNotEmpty) {
      await _secureStorage.write(
        key: _ownerUserIdKey,
        value: _ownerUserId,
      );
    } else {
      await _secureStorage.delete(key: _ownerUserIdKey);
    }

    if (_defaultOperatingCashAccountId.isNotEmpty) {
      await _secureStorage.write(
        key: _defaultOperatingCashAccountIdKey,
        value: _defaultOperatingCashAccountId,
      );
    } else {
      await _secureStorage.delete(key: _defaultOperatingCashAccountIdKey);
    }

    if (_permissions.isNotEmpty) {
      await _secureStorage.write(
        key: _permissionsKey,
        value: jsonEncode(_permissions),
      );
    } else {
      await _secureStorage.delete(key: _permissionsKey);
    }

    if (role == AppRole.assistant) {
      validateBusinessContext();
    }
  }

  /// Elimina la sesión local del storage seguro y limpia caché en memoria.
  Future<void> clear() async {
    _userId = '';
    _userName = '';
    _role = null;
    _ownerUserId = '';
    _defaultOperatingCashAccountId = '';
    _permissions = const {};
    PreferencesStorage.instance.clear();
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _userNameKey);
    await _secureStorage.delete(key: _userRoleKey);
    await _secureStorage.delete(key: _ownerUserIdKey);
    await _secureStorage.delete(key: _defaultOperatingCashAccountIdKey);
    await _secureStorage.delete(key: _permissionsKey);
  }

  static Map<String, bool> _decodePermissions(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final out = <String, bool>{};
      for (final entry in decoded.entries) {
        out[entry.key.toString()] = entry.value == true;
      }
      return out;
    } catch (_) {
      return const {};
    }
  }
}
