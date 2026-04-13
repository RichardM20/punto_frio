import 'package:firebase_auth/firebase_auth.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Acceso a autenticación Firebase vía [AuthFirebaseService].
class AuthRepository {
  final AuthFirebaseService _authService;

  /// Stream del usuario actual (null si no hay sesión).
  Stream<User?> get onAuthStateChanged => _authService.authStateChanges;

  AuthRepository({required AuthFirebaseService authService})
    : _authService = authService;

  /// Inicia sesión con correo y contraseña; retorna el [User] o relanza el error.
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _authService.signIn(email, password);
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  /// Registra usuario con correo/contraseña y actualiza display name en Auth.
  Future<User?> signUp(AuthModel authModel) async {
    try {
      final credential = await _authService.signUp(authModel.toJson());
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  /// Cierra la sesión actual en Firebase Auth.
  Future<void> logout() => _authService.signOut();
}
