import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/data/mappers/legacy_product_migrator.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';

/// Result of a batch migration run.
class MigrationResult {
  const MigrationResult({
    required this.total,
    required this.migrated,
    required this.cleaned,
    required this.skipped,
    required this.errors,
  });

  final int total;
  final int migrated;

  /// Productos configurables donde se eliminaron campos legacy (`prices`, etc.).
  final int cleaned;
  final int skipped;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

/// One-shot service that migrates all legacy product documents to the
/// configurable structure and removes legacy fields on re-run. Idempotent.
class LegacyProductMigrationService {
  LegacyProductMigrationService({required FirebaseService firebaseService})
      : _firestore = firebaseService.firestore;

  final FirebaseFirestore _firestore;

  /// Migrates products without `pricing_mode` and cleans legacy fields on
  /// already-configurable docs (`prices`, `costPerBoxCOP`, …).
  ///
  /// Uses Firestore `WriteBatch` with 500-doc chunks (Firestore batch limit).
  Future<bool> hasPendingWorkForUser(String userId) async {
    final collection = _firestore.collection(collectionNameProduct);
    final snapshot =
        await collection.where('user_id', isEqualTo: userId).get();

    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (LegacyProductMigrator.needsMigration(data)) return true;
      try {
        if (LegacyProductMigrator.buildLegacyCleanupPatch(data) != null) {
          return true;
        }
        if (LegacyProductMigrator.hasLegacyFieldsToRemove(data)) {
          return true;
        }
      } catch (_) {
        return true;
      }
    }
    return false;
  }

  Future<MigrationResult> migrateAllForUser(String userId) async {
    final collection = _firestore.collection(collectionNameProduct);
    final snapshot =
        await collection.where('user_id', isEqualTo: userId).get();

    final docs = snapshot.docs;
    var migrated = 0;
    var cleaned = 0;
    var skipped = 0;
    final errors = <String>[];

    final toWrite = <(DocumentReference, Map<String, dynamic>)>[];

    for (final doc in docs) {
      final data = doc.data();

      if (LegacyProductMigrator.needsMigration(data)) {
        try {
          final result = LegacyProductMigrator.migrateDocument(data);

          final patch = <String, dynamic>{};
          for (final key in const [
            'pricing_mode',
            'sell_cold',
            'sell_ambient',
            'base_unit_type',
            'cost_per_base_unit_cop',
            'cost_reference_template_id',
            'cost_reference_input_cop',
            'sale_presentations',
          ]) {
            if (result.containsKey(key)) {
              patch[key] = result[key];
            }
          }

          if (patch.isNotEmpty) {
            toWrite.add((doc.reference, patch));
          } else {
            skipped++;
          }
        } catch (e) {
          errors.add('${doc.id}: $e');
        }
        continue;
      }

      try {
        final cleanup = LegacyProductMigrator.buildLegacyCleanupPatch(data);
        if (cleanup != null) {
          toWrite.add((doc.reference, cleanup));
        } else if (LegacyProductMigrator.hasLegacyFieldsToRemove(data)) {
          errors.add(
            '${doc.id}: no se pudo limpiar legacy (falta costo base o presentaciones)',
          );
        } else {
          skipped++;
        }
      } catch (e) {
        errors.add('${doc.id}: $e');
      }
    }

    const batchLimit = 500;
    for (var i = 0; i < toWrite.length; i += batchLimit) {
      final batch = _firestore.batch();
      final end =
          (i + batchLimit > toWrite.length) ? toWrite.length : i + batchLimit;

      for (var j = i; j < end; j++) {
        final (ref, patch) = toWrite[j];
        batch.update(ref, patch);
        if (patch.containsKey('pricing_mode')) {
          migrated++;
        } else {
          cleaned++;
        }
      }

      await batch.commit();
    }

    return MigrationResult(
      total: docs.length,
      migrated: migrated,
      cleaned: cleaned,
      skipped: skipped,
      errors: errors,
    );
  }
}
