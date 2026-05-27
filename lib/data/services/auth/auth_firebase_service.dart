import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Autenticación con Firebase Auth (email/contraseña y sesión).
class AuthFirebaseService {
  static const _secondaryAppName = 'AssistantCreator';

  final FirebaseAuth _auth = FirebaseAuth.instance;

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

  /// Crea cuenta con email/password y persiste el nombre en el perfil.
  Future<UserCredential> signUp(Map<String, dynamic> userData) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: userData['email'] ?? '',
        password: userData['password'] ?? '',
      );

      await credential.user?.updateDisplayName(userData['name'] ?? '');
      await credential.user?.reload();
      return credential;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Crea cuenta de ayudante sin cerrar la sesión del dueño (app Firebase secundaria).
  Future<UserCredential> createAssistantAccount({
    required String email,
    required String password,
    required String name,
  }) async {
    FirebaseApp secondaryApp;
    try {
      secondaryApp = Firebase.app(_secondaryAppName);
    } catch (_) {
      secondaryApp = await Firebase.initializeApp(
        name: _secondaryAppName,
        options: Firebase.app().options,
      );
    }

    final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
    try {
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
      await secondaryAuth.signOut();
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
