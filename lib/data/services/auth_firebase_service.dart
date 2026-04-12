import 'package:firebase_auth/firebase_auth.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class AuthFirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para escuchar cambios en el estado del usuario (logueado/no logueado)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Obtener el usuario actual
  User? get currentUser => _auth.currentUser;

  /// Texto para mostrar en la UI: [User.displayName], [User.email] o «Usuario».
  ///
  /// [user] - Si se omite, usa [currentUser] (útil con [authStateChanges]).
  String sessionDisplayLabel([User? user]) {
    final u = user ?? currentUser;
    if (u == null) return 'Usuario';
    final name = u.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = u.email?.trim();
    if (email != null && email.isNotEmpty) return email;
    return 'Usuario';
  }

  /// Iniciar sesión con correo y contraseña
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
  // lib/data/services/auth_service.dart

  Future<UserCredential> signUp(Map<String, dynamic> userData) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: userData['email'] ?? '',
        password: userData['password'] ?? '',
      );

      // Guardamos el nombre en el perfil de Firebase Auth
      await credential.user?.updateDisplayName(userData['name'] ?? '');

      // Forzamos la recarga para que el cambio de nombre sea visible de inmediato
      await credential.user?.reload();

      return credential;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Recuperar contraseña
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
