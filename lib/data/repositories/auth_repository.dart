import 'package:firebase_auth/firebase_auth.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

class AuthRepository {
  final AuthFirebaseService _authService;

  Stream<User?> get onAuthStateChanged => _authService.authStateChanges;

  AuthRepository({required AuthFirebaseService authService})
    : _authService = authService;

  Future<User?> login(String email, String password) async {
    try {
      final credential = await _authService.signIn(email, password);
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> signUp(AuthModel authModel) async {
    try {
      final credential = await _authService.signUp(authModel.toJson());
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() => _authService.signOut();
}
