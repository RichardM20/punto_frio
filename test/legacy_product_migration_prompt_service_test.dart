import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/release_notes/legacy_product_migration_prompt_config.dart';
import 'package:punto_frio_donde_angel/core/services/legacy_product_migration_prompt_service.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const versionKey = LegacyProductMigrationPromptConfig.promptVersionKey;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PreferencesStorage.instance.resetSharedPreferencesCacheForTest();
  });

  LegacyProductMigrationPromptService service() {
    return LegacyProductMigrationPromptService(
      preferences: PreferencesStorage.instance,
    );
  }

  test('shouldShowForcedPrompt false after markPromptCompleted', () async {
    final promptService = service();
    await promptService.markPromptCompleted();
    expect(await promptService.shouldShowForcedPrompt(), isFalse);
  });

  test('markPromptCompleted persists version key', () async {
    final promptService = service();
    await promptService.markPromptCompleted();
    final stored = await PreferencesStorage.instance
        .getCompletedLegacyProductMigrationVersion();
    expect(stored, versionKey);
  });
}
