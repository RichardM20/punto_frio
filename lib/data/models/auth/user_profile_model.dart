import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';

/// Perfil de usuario en Firestore `users/{uid}`.
class UserProfileModel {
  const UserProfileModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.ownerUserId,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String name;
  final AppRole role;

  /// Dueño del negocio compartido; obligatorio si [role] es [AppRole.assistant].
  final String? ownerUserId;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// `user_id` de documentos operativos (productos, ventas, fiados, etc.).
  String get businessUserId {
    if (role == AppRole.assistant) {
      return (ownerUserId ?? '').trim();
    }
    return uid;
  }

  factory UserProfileModel.fromFirestore({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final role = AppRoleFirestore.fromFirestoreValue(
      data['role'] as String?,
    );
    if (role == null) {
      throw FormatException('Rol inválido en users/$uid');
    }
    final ownerUserId = (data['owner_user_id'] as String?)?.trim();
    return UserProfileModel(
      uid: uid,
      email: (data['email'] as String? ?? '').trim(),
      name: (data['name'] as String? ?? '').trim(),
      role: role,
      ownerUserId: ownerUserId?.isEmpty == true ? null : ownerUserId,
      createdAt: _parseTimestamp(data['created_at']),
      updatedAt: _parseTimestamp(data['updated_at']),
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'email': email,
      'name': name,
      'role': AppRoleFirestore.toFirestoreValue(role),
      if (ownerUserId != null && ownerUserId!.isNotEmpty)
        'owner_user_id': ownerUserId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }

  /// Valida que un ayudante tenga dueño de negocio vinculado.
  void validateBusinessContext() {
    if (role == AppRole.assistant && businessUserId.isEmpty) {
      throw const ValidationFailure(
        'Perfil de ayudante incompleto. Contacta al dueño del negocio.',
      );
    }
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    // Firestore Timestamp se normaliza en el servicio si hace falta.
    return null;
  }
}
