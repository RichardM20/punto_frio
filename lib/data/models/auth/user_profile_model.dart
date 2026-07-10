import 'package:punto_frio_donde_angel/core/auth/app_permission.dart';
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
    this.cashCloseReminderEnabled = true,
    this.cashCloseReminderHour = 22,
    this.cashCloseReminderMinute = 0,
    this.defaultOperatingCashAccountId,
    this.permissions = const {},
    this.businessDisplayName = '',
  });

  final String uid;
  final String email;
  final String name;
  final AppRole role;

  /// Dueño del negocio compartido; obligatorio si [role] es [AppRole.assistant].
  final String? ownerUserId;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Recordatorio diario de cierre de caja (solo dueño escribe en Firestore).
  final bool cashCloseReminderEnabled;
  final int cashCloseReminderHour;
  final int cashCloseReminderMinute;

  /// Caja menor por defecto para cobros en efectivo (solo ayudantes).
  final String? defaultOperatingCashAccountId;

  /// Permisos granulares (`true` = concedido). Dueño: todos en Firestore; ayudante: editables por el dueño.
  final Map<String, bool> permissions;

  /// Nombre del negocio mostrado en el AppBar de Inventario (solo dueño escribe).
  final String businessDisplayName;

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
      cashCloseReminderEnabled:
          data['cash_close_reminder_enabled'] as bool? ?? true,
      cashCloseReminderHour:
          (data['cash_close_reminder_hour'] as num?)?.toInt() ?? 22,
      cashCloseReminderMinute:
          (data['cash_close_reminder_minute'] as num?)?.toInt() ?? 0,
      defaultOperatingCashAccountId: _optionalTrimmedId(
        data['default_operating_cash_account_id'],
      ),
      permissions: _parsePermissions(data['permissions']),
      businessDisplayName:
          (data['business_display_name'] as String? ?? '').trim(),
    );
  }

  static Map<String, bool> _parsePermissions(dynamic raw) {
    if (raw is! Map) return const {};
    final out = <String, bool>{};
    for (final entry in raw.entries) {
      final key = entry.key.toString().trim();
      if (key.isEmpty) continue;
      out[key] = entry.value == true;
    }
    return out;
  }

  static String? _optionalTrimmedId(dynamic raw) {
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'email': email,
      'name': name,
      'role': AppRoleFirestore.toFirestoreValue(role),
      if (ownerUserId != null && ownerUserId!.isNotEmpty)
        'owner_user_id': ownerUserId,
      if (defaultOperatingCashAccountId != null &&
          defaultOperatingCashAccountId!.isNotEmpty)
        'default_operating_cash_account_id': defaultOperatingCashAccountId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (permissions.isNotEmpty) 'permissions': permissions,
    };
  }

  /// Permisos efectivos según rol y mapa en Firestore.
  Set<AppPermission> get effectivePermissions {
    return AppPermission.resolveEffectiveForRole(
      role: role,
      stored: permissions,
    );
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
