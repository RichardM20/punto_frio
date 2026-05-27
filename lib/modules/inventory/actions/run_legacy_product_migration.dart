import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/inventory/legacy_product_migration_service.dart';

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
    AlertDialog(
      title: const Text('Migrar productos legacy'),
      content: const Text(
        'Esto convertirá todos los productos sin "pricing_mode" '
        'a la estructura configurable.\n\n'
        'La operación es segura y se puede ejecutar varias veces.',
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Get.back(result: true),
          child: const Text('Migrar'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    final service = LegacyProductMigrationService(
      firebaseService: Get.find<FirebaseService>(),
    );
    final userId = UserSessionStorageService.instance.businessUserId;

    final result = await service.migrateAllForUser(userId);

    CustomSnackbar.showSuccess(
      title: 'Migración completada',
      message:
          '${result.migrated} migrados, '
          '${result.skipped} ya configurables'
          '${result.hasErrors ? ', ${result.errors.length} errores' : ''}',
    );

    if (result.hasErrors) {
      LoggerService.error(
        'LegacyMigration',
        'Errores: ${result.errors.join('; ')}',
      );
    }
  } catch (e) {
    CustomSnackbar.showError(
      title: 'Error de migración',
      message: e.toString(),
    );
  }
}
