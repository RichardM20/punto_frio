import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/data/mappers/legacy_product_migrator.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';

/// Result of a batch migration run.
class MigrationResult {
  const MigrationResult({
    required this.total,
    required this.migrated,
    required this.skipped,
    required this.errors,
  });

  final int total;
  final int migrated;
  final int skipped;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

/// One-shot service that migrates all legacy product documents to the
/// configurable structure. Safe to run multiple times (idempotent).
class LegacyProductMigrationService {
  LegacyProductMigrationService({required FirebaseService firebaseService})
      : _firestore = firebaseService.firestore;

  final FirebaseFirestore _firestore;

  /// Migrates all products belonging to [userId] that lack `pricing_mode`.
  ///
  /// Uses Firestore `WriteBatch` with 500-doc chunks (Firestore batch limit).
  Future<MigrationResult> migrateAllForUser(String userId) async {
    final collection = _firestore.collection(collectionNameProduct);
    final snapshot =
        await collection.where('user_id', isEqualTo: userId).get();

    final docs = snapshot.docs;
    var migrated = 0;
    var skipped = 0;
    final errors = <String>[];

    final toMigrate = <(DocumentReference, Map<String, dynamic>)>[];

    for (final doc in docs) {
      final data = doc.data();
      if (!LegacyProductMigrator.needsMigration(data)) {
        skipped++;
        continue;
      }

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
          toMigrate.add((doc.reference, patch));
        }
      } catch (e) {
        errors.add('${doc.id}: $e');
      }
    }

    const batchLimit = 500;
    for (var i = 0; i < toMigrate.length; i += batchLimit) {
      final batch = _firestore.batch();
      final end =
          (i + batchLimit > toMigrate.length) ? toMigrate.length : i + batchLimit;

      for (var j = i; j < end; j++) {
        final (ref, patch) = toMigrate[j];
        batch.update(ref, patch);
      }

      await batch.commit();
      migrated += end - i;
    }

    return MigrationResult(
      total: docs.length,
      migrated: migrated,
      skipped: skipped,
      errors: errors,
    );
  }
}
