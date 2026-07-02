import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/auth/authorization_service.dart';
import 'package:punto_frio_donde_angel/core/release_notes/legacy_product_migration_prompt_config.dart';
import 'package:punto_frio_donde_angel/core/services/logger_service.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/inventory/legacy_product_migration_service.dart';

/// Aviso obligatorio una vez por [LegacyProductMigrationPromptConfig.promptVersionKey]
/// para que el dueño migre productos legacy al formato configurable.
class LegacyProductMigrationPromptService {
  LegacyProductMigrationPromptService({
    PreferencesStorage? preferences,
    LegacyProductMigrationService Function()? migrationServiceFactory,
  })  : _preferences = preferences ?? PreferencesStorage.instance,
        _migrationServiceFactory = migrationServiceFactory ??
            (() => LegacyProductMigrationService(
                  firebaseService: Get.find<FirebaseService>(),
                ));

  final PreferencesStorage _preferences;
  final LegacyProductMigrationService Function() _migrationServiceFactory;

  static final LegacyProductMigrationPromptService instance =
      LegacyProductMigrationPromptService();

  String? _completedVersionKeyInSession;

  /// `true` si el dueño aún no migró en esta clave de versión y hay trabajo pendiente.
  Future<bool> shouldShowForcedPrompt() async {
    if (!AuthorizationService.instance.capabilities.canEditProducts) {
      return false;
    }

    const versionKey = LegacyProductMigrationPromptConfig.promptVersionKey;
    if (_completedVersionKeyInSession == versionKey) return false;

    final completed =
        await _preferences.getCompletedLegacyProductMigrationVersion();
    if (completed == versionKey) {
      _completedVersionKeyInSession = versionKey;
      return false;
    }

    final userId = UserSessionStorageService.instance.businessUserId;
    final hasPending =
        await _migrationServiceFactory().hasPendingWorkForUser(userId);
    if (!hasPending) {
      LoggerService.debug(
        'LegacyProductMigrationPromptService',
        'Sin productos pendientes; se omite modal forzado',
      );
      await markPromptCompleted();
      return false;
    }

    return true;
  }

  /// Persiste que el dueño completó la migración forzada de esta versión.
  Future<void> markPromptCompleted() async {
    const versionKey = LegacyProductMigrationPromptConfig.promptVersionKey;
    _completedVersionKeyInSession = versionKey;
    await _preferences.setCompletedLegacyProductMigrationVersion(versionKey);
  }
}
