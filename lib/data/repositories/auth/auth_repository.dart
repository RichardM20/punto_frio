import 'package:firebase_auth/firebase_auth.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Acceso a autenticación Firebase y sesión local con rol.
class AuthRepository {
  AuthRepository({
    required AuthFirebaseService authService,
    required UserProfileRepository userProfileRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _authService = authService,
       _userProfileRepository = userProfileRepository,
       _userSessionStorage = userSessionStorage;

  final AuthFirebaseService _authService;
  final UserProfileRepository _userProfileRepository;
  final UserSessionStorageService _userSessionStorage;

  /// Inicia sesión con correo y contraseña; persiste uid, nombre y rol.
  Future<User?> login(String email, String password) async {
    try {
      final credential = await _authService.signIn(email, password);
      final user = credential.user;
      if (user == null) return null;
      await _persistSessionFromAuthUser(user);
      return user;
    } catch (e) {
      rethrow;
    }
  }

  /// Registro público: siempre crea cuenta Auth + perfil `owner` en Firestore.
  Future<User?> signUp(AuthModel authModel) async {
    try {
      final credential = await _authService.signUp(authModel.toJson());
      final user = credential.user;
      if (user == null) return null;

      final sessionUserName = _resolveDisplayName(user, authModel.name);
      final ownerProfile = await _userProfileRepository.createOwnerProfile(
        uid: user.uid,
        email: authModel.email.trim(),
        name: sessionUserName,
      );
      final withPermissions =
          await _userProfileRepository.ensurePermissionsBootstrap(
        profile: ownerProfile,
      );

      await _userSessionStorage.saveSessionUser(
        userId: user.uid,
        userName: sessionUserName,
        role: AppRole.owner,
        permissions: withPermissions.permissions,
      );
      AuthorizationService.instance.notifySessionUpdated();
      await BusinessBrandingService.instance.loadFromOwnerProfile(
        userProfileRepository: _userProfileRepository,
      );
      return user;
    } catch (e) {
      rethrow;
    }
  }

  /// Alta de ayudante por el dueño (Auth secundario + perfil `assistant`).
  Future<UserProfileModel> createAssistantAccount({
    required String name,
    required String email,
    required String password,
    String? defaultOperatingCashAccountId,
  }) async {
    if (!AuthorizationService.instance.isOwner) {
      throw const PermissionFailure('Solo el dueño puede crear ayudantes.');
    }

    final credential = await _authService.createAssistantAccount(
      email: email,
      password: password,
      name: name,
    );
    final user = credential.user;
    if (user == null) {
      throw const UnknownFailure('No se pudo crear la cuenta del ayudante.');
    }

    final displayName = _resolveDisplayName(user, name);
    final created = await _userProfileRepository.createAssistantProfile(
      uid: user.uid,
      email: email.trim(),
      name: displayName,
      ownerUserId: _userSessionStorage.userId,
      defaultOperatingCashAccountId: defaultOperatingCashAccountId,
    );
    return _userProfileRepository.ensurePermissionsBootstrap(profile: created);
  }

  /// Sincroniza rol al abrir la app: Firestore o dueño para cuentas pre-RBAC.
  ///
  /// Si existe perfil `assistant`, se respeta. Si no hay doc `users`, se crea `owner`.
  Future<void> refreshStoredSessionRole() async {
    final storage = _userSessionStorage;
    if (storage.userId.isEmpty) return;

    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser == null || fbUser.uid != storage.userId) {
      if (storage.role != AppRole.owner) {
        await storage.saveSessionUser(
          userId: storage.userId,
          userName: storage.userName,
          role: AppRole.owner,
          ownerUserId: '',
        );
      }
      return;
    }

    final displayName = _resolveDisplayName(fbUser, storage.userName);
    await _persistSessionFromProfile(
      uid: fbUser.uid,
      email: fbUser.email ?? '',
      displayName: displayName,
    );
  }

  /// Cierra la sesión actual en Firebase Auth.
  Future<void> logout() => _authService.signOut();

  Future<void> _persistSessionFromAuthUser(User user) async {
    final displayName = _resolveDisplayName(user, '');
    await _persistSessionFromProfile(
      uid: user.uid,
      email: user.email ?? '',
      displayName: displayName,
    );
  }

  Future<void> _persistSessionFromProfile({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    final profile = await _userProfileRepository.resolveProfileForSession(
      uid: uid,
      email: email,
      displayName: displayName,
    );
    final withPermissions =
        await _userProfileRepository.ensurePermissionsBootstrap(profile: profile);
    await _userSessionStorage.saveSessionUser(
      userId: uid,
      userName: displayName,
      role: withPermissions.role,
      ownerUserId: withPermissions.ownerUserId ?? '',
      defaultOperatingCashAccountId: withPermissions.defaultOperatingCashAccountId,
      permissions: withPermissions.permissions,
    );
    AuthorizationService.instance.notifySessionUpdated();
    await BusinessBrandingService.instance.loadFromOwnerProfile(
      userProfileRepository: _userProfileRepository,
    );
  }

  String _resolveDisplayName(User user, String fallbackName) {
    final fromAuth = (user.displayName ?? '').trim();
    if (fromAuth.isNotEmpty) return fromAuth;
    return fallbackName.trim();
  }
}
