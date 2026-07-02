import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/mappers/legacy_product_migrator.dart';

void main() {
  group('LegacyProductMigrator.needsMigration', () {
    test('true when pricing_mode is absent', () {
      expect(LegacyProductMigrator.needsMigration({'name': 'Poker'}), isTrue);
    });

    test('true when pricing_mode is empty string', () {
      final doc = {'name': 'Poker', 'pricing_mode': ''};
      expect(LegacyProductMigrator.needsMigration(doc), isTrue);
    });

    test('false when pricing_mode is present', () {
      final doc = {'name': 'Poker', 'pricing_mode': 'dual'};
      expect(LegacyProductMigrator.needsMigration(doc), isFalse);
    });
  });

  group('LegacyProductMigrator.migrateDocument', () {
    test('dual: fria + Caliente prices with different values', () {
      final doc = _legacyDoc(prices: {
        'unit_fria': 3000,
        'unit_Caliente': 2500,
        'sixpack_fria': 15000,
        'sixpack_Caliente': 13000,
        'box_fria': 55000,
        'box_Caliente': 50000,
      });

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['pricing_mode'], 'dual');
      expect(migrated['sell_cold'], isTrue);
      expect(migrated['sell_ambient'], isTrue);
      expect(migrated['cost_per_base_unit_cop'], isNotNull);

      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      expect(presentations.length, 3);

      final unidad = presentations.firstWhere((p) => p['id'] == 'unidad');
      expect(unidad['price_cold_cop'], 3000);
      expect(unidad['price_ambient_cop'], 2500);
      expect(unidad['conversion_factor'], 1);

      final sixpack = presentations.firstWhere((p) => p['id'] == 'sixpack');
      expect(sixpack['price_cold_cop'], 15000);
      expect(sixpack['price_ambient_cop'], 13000);
      expect(sixpack['conversion_factor'], 6);

      final caja = presentations.firstWhere((p) => p['id'] == 'caja');
      expect(caja['price_cold_cop'], 55000);
      expect(caja['price_ambient_cop'], 50000);
      expect(caja['conversion_factor'], 24);
    });

    test('cold_only: only _fria prices present', () {
      final doc = _legacyDoc(prices: {
        'unit_fria': 3000,
        'sixpack_fria': 15000,
        'box_fria': 55000,
      });

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['pricing_mode'], 'cold_only');
      expect(migrated['sell_cold'], isTrue);

      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      expect(presentations.length, 3);

      final unidad = presentations.firstWhere((p) => p['id'] == 'unidad');
      expect(unidad['price_cold_cop'], 3000);
      expect(unidad.containsKey('price_ambient_cop'), isFalse);
    });

    test('ambient_only: only _Caliente prices present', () {
      final doc = _legacyDoc(prices: {
        'unit_Caliente': 2500,
        'box_Caliente': 50000,
      });

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['pricing_mode'], 'ambient_only');
      expect(migrated['sell_ambient'], isTrue);

      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      expect(presentations.length, 2);

      final unidad = presentations.firstWhere((p) => p['id'] == 'unidad');
      expect(unidad['price_ambient_cop'], 2500);
    });

    test('single: fria == Caliente for all unit types', () {
      final doc = _legacyDoc(prices: {
        'unit_fria': 3000,
        'unit_Caliente': 3000,
        'sixpack_fria': 15000,
        'sixpack_Caliente': 15000,
        'box_fria': 55000,
        'box_Caliente': 55000,
      });

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['pricing_mode'], 'single');

      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      final unidad = presentations.firstWhere((p) => p['id'] == 'unidad');
      expect(unidad['price_single_cop'], 3000);
    });

    test('empty prices: defaults to dual with no presentations', () {
      final doc = _legacyDoc(prices: {});

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['pricing_mode'], 'dual');
      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      expect(presentations, isEmpty);
    });

    test('no costPerBoxCOP: cost fields are 0 or absent', () {
      final doc = _legacyDoc(
        prices: {'unit_fria': 3000},
        costPerBoxCOP: 0,
      );

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated.containsKey('cost_per_base_unit_cop'), isFalse);
      expect(migrated['cost_reference_template_id'], 'caja');
    });

    test('costPerBoxCOP correctly normalized to cost_per_base_unit_cop', () {
      final doc = _legacyDoc(
        prices: {'unit_fria': 3000},
        costPerBoxCOP: 48000,
        unitsPerBox: 24,
      );

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['cost_per_base_unit_cop'], 2000);
      expect(migrated['cost_reference_input_cop'], 48000);
      expect(migrated['cost_reference_template_id'], 'caja');
    });

    test('custom unitsPerBox is respected', () {
      final doc = _legacyDoc(
        prices: {'box_fria': 60000},
        unitsPerBox: 30,
        costPerBoxCOP: 30000,
      );

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      final caja = presentations.firstWhere((p) => p['id'] == 'caja');
      expect(caja['conversion_factor'], 30);
      expect(migrated['cost_per_base_unit_cop'], 1000);
    });

    test('preserves original fields', () {
      final doc = _legacyDoc(
        prices: {'unit_fria': 3000},
        extras: {
          'name': 'Aguila',
          'stockUnits': 100,
          'imageUrl': 'https://img.test/a.png',
          'minimumThreshold': 24,
        },
      );

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      expect(migrated['name'], 'Aguila');
      expect(migrated['stockUnits'], 100);
      expect(migrated['imageUrl'], 'https://img.test/a.png');
      expect(migrated['minimumThreshold'], 24);
      expect(migrated['prices'], isNotNull);
    });

    test('skips already-migrated document', () {
      final doc = {
        'name': 'Poker',
        'pricing_mode': 'dual',
        'prices': {'unit_fria': 3000},
      };

      final result = LegacyProductMigrator.migrateDocument(doc);

      expect(result['pricing_mode'], 'dual');
      expect(result.containsKey('sale_presentations'), isFalse);
    });

    test('only presentations with at least one price > 0 are included', () {
      final doc = _legacyDoc(prices: {
        'unit_fria': 3000,
        'sixpack_fria': 0,
        'sixpack_Caliente': 0,
      });

      final migrated = LegacyProductMigrator.migrateDocument(doc);
      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;

      expect(presentations.length, 1);
      expect(presentations.first['id'], 'unidad');
    });

    test('handles num values in prices (doubles from web Firestore)', () {
      final doc = _legacyDoc(prices: {
        'unit_fria': 3000.0,
        'box_Caliente': 50000.5,
      });

      final migrated = LegacyProductMigrator.migrateDocument(doc);

      final presentations =
          migrated['sale_presentations'] as List<Map<String, dynamic>>;
      expect(presentations.length, 2);
    });
  });

  group('LegacyProductMigrator.buildLegacyCleanupPatch', () {
    test('hasLegacyFieldsToRemove when configurable doc still has prices', () {
      final doc = {
        'pricing_mode': 'dual',
        'sale_presentations': [
          {'id': 'unidad', 'name': 'Unidad', 'conversion_factor': 1},
        ],
        'cost_per_base_unit_cop': 2000,
        'prices': {'unit_fria': 3000},
        'costPerBoxCOP': 48000,
      };
      expect(LegacyProductMigrator.hasLegacyFieldsToRemove(doc), isTrue);
      expect(LegacyProductMigrator.needsMigration(doc), isFalse);
    });

    test('cleanup patch deletes legacy fields and keeps v2 cost', () {
      final doc = {
        'pricing_mode': 'dual',
        'base_unit_type': 'unidad',
        'unitsPerBox': 24,
        'cost_per_base_unit_cop': 2000,
        'cost_reference_input_cop': 48000,
        'cost_reference_template_id': 'caja',
        'sale_presentations': [
          {
            'id': 'unidad',
            'name': 'Unidad',
            'conversion_factor': 1,
            'price_cold_cop': 3000,
            'price_ambient_cop': 2500,
          },
        ],
        'prices': {'unit_fria': 3000},
        'costPerBoxCOP': 48000,
        'targetMarginPercentAmbient': 30,
        'targetMarginPercentCold': 30,
      };

      final patch = LegacyProductMigrator.buildLegacyCleanupPatch(doc);
      expect(patch, isNotNull);
      expect(patch!['prices'], isNotNull);
      expect(patch['costPerBoxCOP'], isNotNull);
      expect(patch.containsKey('cost_per_base_unit_cop'), isFalse);
    });

    test('derives cost_per_base_unit_cop from costPerBoxCOP before delete', () {
      final doc = {
        'pricing_mode': 'dual',
        'base_unit_type': 'unidad',
        'unitsPerBox': 24,
        'costPerBoxCOP': 48000,
        'sale_presentations': [
          {'id': 'unidad', 'name': 'Unidad', 'conversion_factor': 1},
        ],
        'prices': {'unit_fria': 3000},
      };

      final patch = LegacyProductMigrator.buildLegacyCleanupPatch(doc);
      expect(patch, isNotNull);
      expect(patch!['cost_per_base_unit_cop'], 2000);
      expect(patch['cost_reference_input_cop'], 48000);
      expect(patch['cost_reference_template_id'], 'caja');
    });
  });
}

Map<String, dynamic> _legacyDoc({
  required Map<String, dynamic> prices,
  int costPerBoxCOP = 48000,
  int unitsPerBox = 24,
  Map<String, dynamic>? extras,
}) {
  return {
    'name': 'Poker',
    'stockUnits': 48,
    'minimumThreshold': 12,
    'unitsPerBox': unitsPerBox,
    'costPerBoxCOP': costPerBoxCOP,
    'targetMarginPercentAmbient': 30,
    'targetMarginPercentCold': 35,
    'prices': prices,
    if (extras != null) ...extras,
  };
}
