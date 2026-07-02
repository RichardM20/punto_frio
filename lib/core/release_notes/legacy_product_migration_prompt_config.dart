/// Clave de versión que exige la migración forzada de productos legacy → configurable.
///
/// Actualizar solo cuando una release nueva deba volver a mostrar el aviso obligatorio.
class LegacyProductMigrationPromptConfig {
  LegacyProductMigrationPromptConfig._();

  /// Debe coincidir con la versión que introduce el modal forzado (`pubspec.yaml`).
  static const String promptVersionKey = '2.6.1+32';
}
