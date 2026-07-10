import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/constants/business_branding_constants.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Lectura y escritura de perfiles en `users/{uid}`.
class UserFirestoreService {
  UserFirestoreService({required FirebaseService firebaseService})
    : _firebase = firebaseService;

  final FirebaseService _firebase;

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firebase.firestore.collection(collectionNameUsers);

  /// Obtiene el perfil del usuario o `null` si no existe.
  Future<UserProfileModel?> getProfile(String uid) async {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) return null;
    try {
      final snap = await _usersCol.doc(trimmed).get();
      if (!snap.exists || snap.data() == null) return null;
      return UserProfileModel.fromFirestore(
        uid: trimmed,
        data: _normalizeTimestamps(snap.data()!),
      );
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lista ayudantes vinculados a un dueño (`owner_user_id` + `role == assistant`).
  ///
  /// Puede requerir índice compuesto en Firestore: `owner_user_id` ASC, `role` ASC.
  Future<List<UserProfileModel>> fetchAssistantsForOwner(
    String ownerUserId,
  ) async {
    final trimmedOwner = ownerUserId.trim();
    if (trimmedOwner.isEmpty) return const [];
    try {
      final snapshot = await _usersCol
          .where('owner_user_id', isEqualTo: trimmedOwner)
          .where('role', isEqualTo: AppRoleFirestore.assistant)
          .get();
      return snapshot.docs
          .map(
            (doc) => UserProfileModel.fromFirestore(
              uid: doc.id,
              data: _normalizeTimestamps(doc.data()),
            ),
          )
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Crea o actualiza el perfil del usuario autenticado.
  Future<UserProfileModel> upsertProfile({
    required String uid,
    required String email,
    required String name,
    required AppRole role,
    String? ownerUserId,
    String? defaultOperatingCashAccountId,
  }) async {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Usuario no válido');
    }
    try {
      final ref = _usersCol.doc(trimmed);
      final existing = await ref.get();
      final now = FieldValue.serverTimestamp();
      final trimmedOwner = ownerUserId?.trim() ?? '';
      final trimmedCashId = defaultOperatingCashAccountId?.trim() ?? '';
      final existingPermissions = existing.data()?['permissions'];
      final hasStoredPermissions = existingPermissions is Map &&
          existingPermissions.isNotEmpty &&
          !AppPermission.storedNeedsBootstrap(
            Map<String, bool>.from(
              existingPermissions.map(
                (k, v) => MapEntry(k.toString(), v == true),
              ),
            ),
          );
      final data = <String, dynamic>{
        'email': email.trim(),
        'name': name.trim(),
        'role': AppRoleFirestore.toFirestoreValue(role),
        'updated_at': now,
        if (!existing.exists) 'created_at': now,
        if (role == AppRole.assistant && trimmedOwner.isNotEmpty)
          'owner_user_id': trimmedOwner,
        if (role == AppRole.assistant && trimmedCashId.isNotEmpty)
          'default_operating_cash_account_id': trimmedCashId,
        if (!hasStoredPermissions)
          'permissions': role == AppRole.owner
              ? AppPermission.ownerFirestoreMap()
              : AppPermission.toFirestoreMap(
                  AppPermission.defaultAssistantPermissions(),
                ),
      };
      await ref.set(data, SetOptions(merge: true));
      final saved = await ref.get();
      return UserProfileModel.fromFirestore(
        uid: trimmed,
        data: _normalizeTimestamps(saved.data() ?? data),
      );
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Dueño actualiza la caja menor asignada a un ayudante de su negocio.
  Future<UserProfileModel> updateAssistantOperatingCashAccount({
    required String assistantUid,
    required String ownerUserId,
    String? defaultOperatingCashAccountId,
  }) async {
    final trimmedAssistant = assistantUid.trim();
    final trimmedOwner = ownerUserId.trim();
    if (trimmedAssistant.isEmpty || trimmedOwner.isEmpty) {
      throw const ValidationFailure('Ayudante o dueño no válido.');
    }
    try {
      final ref = _usersCol.doc(trimmedAssistant);
      final existing = await ref.get();
      if (!existing.exists || existing.data() == null) {
        throw const ValidationFailure('El ayudante no existe.');
      }
      final current = UserProfileModel.fromFirestore(
        uid: trimmedAssistant,
        data: _normalizeTimestamps(existing.data()!),
      );
      if (current.role != AppRole.assistant) {
        throw const ValidationFailure('El usuario no es un ayudante.');
      }
      if (current.businessUserId != trimmedOwner) {
        throw const PermissionFailure(
          'No puedes editar ayudantes de otro negocio.',
        );
      }

      final trimmedCashId = defaultOperatingCashAccountId?.trim() ?? '';
      final data = <String, dynamic>{
        'updated_at': FieldValue.serverTimestamp(),
        if (trimmedCashId.isEmpty)
          'default_operating_cash_account_id': FieldValue.delete()
        else
          'default_operating_cash_account_id': trimmedCashId,
      };
      await ref.set(data, SetOptions(merge: true));
      final saved = await ref.get();
      return UserProfileModel.fromFirestore(
        uid: trimmedAssistant,
        data: _normalizeTimestamps(saved.data()!),
      );
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Escribe `permissions` en Firestore si el usuario aún no tiene el mapa completo.
  Future<UserProfileModel> ensureUserPermissionsIfMissing(String uid) async {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Usuario no válido');
    }
    try {
      final existing = await getProfile(trimmed);
      if (existing == null) {
        throw const ValidationFailure('El usuario no existe.');
      }
      if (!AppPermission.storedNeedsBootstrap(existing.permissions)) {
        return existing;
      }

      final permissions = AppPermission.bootstrapFirestoreMapForRole(
        role: existing.role,
        stored: existing.permissions,
      );
      final ref = _usersCol.doc(trimmed);
      await ref.set(
        <String, dynamic>{
          'permissions': permissions,
          'updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      final saved = await ref.get();
      return UserProfileModel.fromFirestore(
        uid: trimmed,
        data: _normalizeTimestamps(saved.data()!),
      );
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Backfill de permisos para todos los ayudantes del dueño que aún no tengan mapa.
  Future<int> backfillAssistantsPermissionsForOwner(String ownerUserId) async {
    final assistants = await fetchAssistantsForOwner(ownerUserId);
    var updated = 0;
    for (final assistant in assistants) {
      if (!AppPermission.storedNeedsBootstrap(assistant.permissions)) continue;
      await ensureUserPermissionsIfMissing(assistant.uid);
      updated++;
    }
    return updated;
  }

  /// Dueño actualiza permisos granulares de un ayudante.
  Future<UserProfileModel> updateAssistantPermissions({
    required String assistantUid,
    required String ownerUserId,
    required Map<String, bool> permissions,
  }) async {
    final trimmedAssistant = assistantUid.trim();
    final trimmedOwner = ownerUserId.trim();
    if (trimmedAssistant.isEmpty || trimmedOwner.isEmpty) {
      throw const ValidationFailure('Ayudante o dueño no válido.');
    }
    try {
      final ref = _usersCol.doc(trimmedAssistant);
      final existing = await ref.get();
      if (!existing.exists || existing.data() == null) {
        throw const ValidationFailure('El ayudante no existe.');
      }
      final current = UserProfileModel.fromFirestore(
        uid: trimmedAssistant,
        data: _normalizeTimestamps(existing.data()!),
      );
      if (current.role != AppRole.assistant) {
        throw const ValidationFailure('El usuario no es un ayudante.');
      }
      if (current.businessUserId != trimmedOwner) {
        throw const PermissionFailure(
          'No puedes editar ayudantes de otro negocio.',
        );
      }

      final normalized = <String, bool>{
        for (final p in AppPermission.values) p.firestoreKey: false,
      };
      for (final entry in permissions.entries) {
        final key = entry.key.trim();
        if (key.isEmpty) continue;
        normalized[key] = entry.value;
      }

      final data = <String, dynamic>{
        'permissions': normalized,
        'updated_at': FieldValue.serverTimestamp(),
      };
      await ref.set(data, SetOptions(merge: true));
      final saved = await ref.get();
      return UserProfileModel.fromFirestore(
        uid: trimmedAssistant,
        data: _normalizeTimestamps(saved.data()!),
      );
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Dueño actualiza el nombre del negocio mostrado en Inventario.
  Future<UserProfileModel> updateBusinessDisplayName({
    required String ownerUid,
    required String businessDisplayName,
  }) async {
    final trimmed = ownerUid.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Usuario no válido');
    }
    final normalizedName = businessDisplayName.trim();
    if (normalizedName.isEmpty) {
      throw const ValidationFailure('Indica un nombre para el negocio.');
    }
    if (normalizedName.length > kMaxBusinessDisplayNameLength) {
      throw ValidationFailure(
        'El nombre no puede superar $kMaxBusinessDisplayNameLength caracteres.',
      );
    }
    try {
      final ref = _usersCol.doc(trimmed);
      final existing = await ref.get();
      if (!existing.exists || existing.data() == null) {
        throw const ValidationFailure('No se encontró el perfil del dueño.');
      }
      final current = UserProfileModel.fromFirestore(
        uid: trimmed,
        data: _normalizeTimestamps(existing.data()!),
      );
      if (current.role != AppRole.owner) {
        throw const PermissionFailure(
          'Solo el dueño puede cambiar el nombre del negocio.',
        );
      }

      final data = <String, dynamic>{
        'business_display_name': normalizedName,
        'updated_at': FieldValue.serverTimestamp(),
      };
      await ref.set(data, SetOptions(merge: true));
      final saved = await ref.get();
      return UserProfileModel.fromFirestore(
        uid: trimmed,
        data: _normalizeTimestamps(saved.data()!),
      );
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Actualiza hora y activación del recordatorio de cierre de caja.
  Future<UserProfileModel> updateCashCloseReminderSettings({
    required String ownerUid,
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    final trimmed = ownerUid.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Usuario no válido');
    }
    final normalizedHour = hour.clamp(0, 23);
    final normalizedMinute = minute.clamp(0, 59);
    try {
      final ref = _usersCol.doc(trimmed);
      final data = <String, dynamic>{
        'cash_close_reminder_enabled': enabled,
        'cash_close_reminder_hour': normalizedHour,
        'cash_close_reminder_minute': normalizedMinute,
        'updated_at': FieldValue.serverTimestamp(),
      };
      await ref.set(data, SetOptions(merge: true));
      final saved = await ref.get();
      if (!saved.exists || saved.data() == null) {
        throw const ValidationFailure('No se pudo guardar el recordatorio.');
      }
      return UserProfileModel.fromFirestore(
        uid: trimmed,
        data: _normalizeTimestamps(saved.data()!),
      );
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  Map<String, dynamic> _normalizeTimestamps(Map<String, dynamic> data) {
    final copy = Map<String, dynamic>.from(data);
    for (final key in ['created_at', 'updated_at']) {
      final v = copy[key];
      if (v is Timestamp) {
        copy[key] = v.toDate();
      }
    }
    return copy;
  }
}
