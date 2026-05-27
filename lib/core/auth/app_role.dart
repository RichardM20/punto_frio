/// Rol de usuario en la app (fuente de verdad: Firestore `users/{uid}.role`).
enum AppRole {
  /// Dueño — acceso total.
  owner,

  /// Ayudante — operación diaria limitada.
  assistant,
}

/// Valores persistidos en Firestore para [AppRole].
abstract final class AppRoleFirestore {
  static const owner = 'owner';
  static const assistant = 'assistant';

  /// Parsea el campo `role` del documento de usuario.
  static AppRole? fromFirestoreValue(String? raw) {
    switch (raw?.trim()) {
      case owner:
        return AppRole.owner;
      case assistant:
        return AppRole.assistant;
      default:
        return null;
    }
  }

  /// Serializa [role] para escritura en Firestore.
  static String toFirestoreValue(AppRole role) {
    return switch (role) {
      AppRole.owner => owner,
      AppRole.assistant => assistant,
    };
  }
}
