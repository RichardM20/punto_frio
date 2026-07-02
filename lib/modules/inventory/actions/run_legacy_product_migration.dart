import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/inventory/legacy_product_migration_service.dart';

/// Ejecuta la migración legacy → configurable sin diálogo de confirmación.
///
/// Retorna `null` si el operador no tiene permiso.
Future<MigrationResult?> executeLegacyProductMigration() async {
  if (!AuthorizationService.instance.capabilities.canEditProducts) {
    return null;
  }

  final service = LegacyProductMigrationService(
    firebaseService: Get.find<FirebaseService>(),
  );
  final userId = UserSessionStorageService.instance.businessUserId;
  return service.migrateAllForUser(userId);
}

/// Temporary admin action: migrates all legacy products (without `pricing_mode`)
/// to the configurable structure. Safe to run multiple times.
///
/// (migration): Remove this file after all users have been migrated.
Future<void> runLegacyProductMigration() async {
  if (!AuthorizationService.instance.capabilities.canEditProducts) {
    CustomSnackbar.showFailure(
      const PermissionFailure(
        'Solo el dueño puede migrar productos a configurable.',
      ),
    );
    return;
  }

  final confirmed = await Get.dialog<bool>(
    CustomAlertDialog(
      title: 'Migrar productos legacy',
      cancelButtonLabel: 'Cancelar',
      saveButtonLabel: 'Migrar',
      onCancel: () => Get.back(result: false),
      onSave: () => Get.back(result: true),
      content: const Text(
        'Esto convertirá productos sin "pricing_mode" a la estructura '
        'configurable y eliminará campos legacy (prices, costPerBoxCOP, …) '
        'en productos ya migrados.\n\n'
        'La operación es segura y se puede ejecutar varias veces.',
      ),
    ),
  );

  if (confirmed != true) return;

  try {
    final result = await executeLegacyProductMigration();
    if (result == null) return;
    _showMigrationResultSnackbars(result);
  } catch (e) {
    CustomSnackbar.showError(
      title: 'Error de migración',
      message: e.toString(),
    );
  }
}

/// Snackbars de resultado compartidos (botón manual y modal forzado).
void showLegacyProductMigrationResultSnackbars(MigrationResult result) {
  _showMigrationResultSnackbars(result);
}

void _showMigrationResultSnackbars(MigrationResult result) {
  CustomSnackbar.showSuccess(
    title: 'Migración completada',
    message:
        '${result.migrated} migrados, '
        '${result.cleaned} limpiados, '
        '${result.skipped} sin cambios'
        '${result.hasErrors ? ', ${result.errors.length} errores' : ''}',
  );

  if (result.hasErrors) {
    LoggerService.error(
      'LegacyMigration',
      'Errores: ${result.errors.join('; ')}',
    );
  }
}
