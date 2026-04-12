/// Fallo de dominio o de infraestructura expuesto a la UI de forma uniforme.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.code});

  /// Mensaje apto para mostrar al usuario final.
  final String message;

  /// Código técnico opcional (p. ej. código de Firebase).
  final String? code;

  @override
  String toString() => message;
}

/// Fallo de red o servicio no disponible.
final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.code});
}

/// Fallo de permisos en Firestore o Auth.
final class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message, {super.code});
}

/// Datos o reglas de negocio inválidos antes de persistir.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.code});
}

/// Inventario insuficiente u otra regla de stock.
final class StockFailure extends AppFailure {
  const StockFailure(super.message, {super.code});
}

/// Error no clasificado o desconocido.
final class UnknownFailure extends AppFailure {
  const UnknownFailure(super.message, {super.code});
}

/// Error de autenticación específico.
final class AuthFailure extends AppFailure {
  const AuthFailure(super.message, {super.code});
}
