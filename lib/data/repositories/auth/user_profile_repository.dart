import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Orquesta perfiles de usuario en Firestore `users/{uid}`.
class UserProfileRepository {
  UserProfileRepository({required UserFirestoreService userFirestoreService})
    : _userFirestoreService = userFirestoreService;

  final UserFirestoreService _userFirestoreService;

  Future<UserProfileModel?> getProfile(String uid) =>
      _userFirestoreService.getProfile(uid);

  /// Tras login o sync al abrir app: lee perfil en Firestore.
  ///
  /// Sin documento `users/{uid}` (cuentas pre-RBAC) → crea `owner`.
  /// Valida `owner_user_id` en ayudantes.
  Future<UserProfileModel> resolveProfileForSession({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    final existing = await _userFirestoreService.getProfile(uid);
    if (existing != null) {
      existing.validateBusinessContext();
      return existing;
    }

    return createOwnerProfile(uid: uid, email: email, name: displayName);
  }

  /// Solo el rol; preferir [resolveProfileForSession] para tenant compartido.
  Future<AppRole> resolveRoleForSession({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    final profile = await resolveProfileForSession(
      uid: uid,
      email: email,
      displayName: displayName,
    );
    return profile.role;
  }

  /// Perfil dueño — registro público y migración en primer login sin doc `users`.
  Future<UserProfileModel> createOwnerProfile({
    required String uid,
    required String email,
    required String name,
  }) {
    return _userFirestoreService.upsertProfile(
      uid: uid,
      email: email,
      name: name,
      role: AppRole.owner,
    );
  }

  /// Perfil ayudante — solo desde la app con sesión dueño ([createAssistantAccount]).
  Future<UserProfileModel> createAssistantProfile({
    required String uid,
    required String email,
    required String name,
    required String ownerUserId,
    String? defaultOperatingCashAccountId,
  }) {
    final trimmedOwner = ownerUserId.trim();
    if (trimmedOwner.isEmpty) {
      throw const ValidationFailure('Dueño del negocio no válido.');
    }
    return _userFirestoreService.upsertProfile(
      uid: uid,
      email: email,
      name: name,
      role: AppRole.assistant,
      ownerUserId: trimmedOwner,
      defaultOperatingCashAccountId: defaultOperatingCashAccountId,
    );
  }

  /// Dueño asigna o quita caja menor operativa de un ayudante.
  Future<UserProfileModel> updateAssistantOperatingCashAccount({
    required String assistantUid,
    required String ownerUserId,
    String? defaultOperatingCashAccountId,
  }) {
    return _userFirestoreService.updateAssistantOperatingCashAccount(
      assistantUid: assistantUid,
      ownerUserId: ownerUserId,
      defaultOperatingCashAccountId: defaultOperatingCashAccountId,
    );
  }

  /// Ayudantes del dueño para filtros de historial.
  Future<List<UserProfileModel>> fetchAssistantsForOwner(String ownerUserId) =>
      _userFirestoreService.fetchAssistantsForOwner(ownerUserId);

  /// Dueño actualiza permisos de un ayudante.
  Future<UserProfileModel> updateAssistantPermissions({
    required String assistantUid,
    required String ownerUserId,
    required Map<String, bool> permissions,
  }) {
    return _userFirestoreService.updateAssistantPermissions(
      assistantUid: assistantUid,
      ownerUserId: ownerUserId,
      permissions: permissions,
    );
  }

  /// Dueño actualiza el nombre del negocio en `users/{ownerUid}`.
  Future<UserProfileModel> updateBusinessDisplayName({
    required String ownerUid,
    required String businessDisplayName,
  }) {
    return _userFirestoreService.updateBusinessDisplayName(
      ownerUid: ownerUid,
      businessDisplayName: businessDisplayName,
    );
  }

  /// Persiste preferencias del recordatorio de cierre (solo dueño en su `users/{uid}`).
  Future<UserProfileModel> updateCashCloseReminderSettings({
    required String ownerUid,
    required bool enabled,
    required int hour,
    required int minute,
  }) {
    return _userFirestoreService.updateCashCloseReminderSettings(
      ownerUid: ownerUid,
      enabled: enabled,
      hour: hour,
      minute: minute,
    );
  }

  /// Asegura `users/{uid}.permissions` en Firestore si el mapa no está completo.
  Future<UserProfileModel> ensurePermissionsBootstrap({
    required UserProfileModel profile,
  }) {
    return _userFirestoreService.ensureUserPermissionsIfMissing(profile.uid);
  }
}
