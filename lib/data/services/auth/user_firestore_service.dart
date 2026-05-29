import 'package:cloud_firestore/cloud_firestore.dart';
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
      final data = <String, dynamic>{
        'email': email.trim(),
        'name': name.trim(),
        'role': AppRoleFirestore.toFirestoreValue(role),
        'updated_at': now,
        if (!existing.exists) 'created_at': now,
        if (role == AppRole.assistant && trimmedOwner.isNotEmpty)
          'owner_user_id': trimmedOwner,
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
