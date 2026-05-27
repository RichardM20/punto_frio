import 'package:firebase_auth/firebase_auth.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Acceso a autenticación Firebase vía [AuthFirebaseService].
class AuthRepository {
  final AuthFirebaseService _authService;
  final UserSessionStorageService _userSessionStorage;
  AuthRepository({
    required AuthFirebaseService authService,
    required UserSessionStorageService userSessionStorage,
  }) : _authService = authService,
       _userSessionStorage = userSessionStorage;

  /// Inicia sesión con correo y contraseña; retorna el [User] o relanza el error.
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _authService.signIn(email, password);
      _userSessionStorage.saveSessionUser(
        userId: credential.user?.uid ?? '',
        userName: credential.user?.displayName ?? '',
      );
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  /// Registra usuario con correo/contraseña y actualiza display name en Auth.
  Future<User?> signUp(AuthModel authModel) async {
    try {
      final credential = await _authService.signUp(authModel.toJson());
      final sessionUserName = (credential.user?.displayName ?? '').trim().isNotEmpty
          ? credential.user!.displayName!.trim()
          : authModel.name.trim();
      _userSessionStorage.saveSessionUser(
        userId: credential.user?.uid ?? '',
        userName: sessionUserName,
      );
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  /// Cierra la sesión actual en Firebase Auth.
  Future<void> logout() => _authService.signOut();
}
