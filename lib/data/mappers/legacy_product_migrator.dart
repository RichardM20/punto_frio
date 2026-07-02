import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/utils/products/presentation_pricing_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';

/// Converts a legacy product Firestore document (no `pricing_mode`) to the
/// configurable product structure (`pricing_mode`, `sale_presentations`,
/// `cost_per_base_unit_cop`, etc.).
///
/// Re-running migration on already-configurable docs removes legacy fields
/// (`prices`, `costPerBoxCOP`, …) via [buildLegacyCleanupPatch].
class LegacyProductMigrator {
  LegacyProductMigrator._();

  /// Returns `true` when the document lacks a valid `pricing_mode` and thus
  /// needs migration.
  static bool needsMigration(Map<String, dynamic> doc) {
    final mode = doc['pricing_mode'];
    if (mode == null) return true;
    if (mode is String && mode.trim().isEmpty) return true;
    return false;
  }

  /// Pure function: takes a raw Firestore doc map and returns a **new** map
  /// with configurable fields populated. Original fields are preserved.
  static Map<String, dynamic> migrateDocument(Map<String, dynamic> doc) {
    if (!needsMigration(doc)) return Map<String, dynamic>.from(doc);

    final prices = _parsePrices(doc['prices']);
    final mode = _inferPricingMode(prices);
    final modeStr = pricingModeFirestoreValue(mode);

    final unitsPerBox = _intField(doc, 'unitsPerBox', fallback: 24);
    final effectiveUnitsPerBox = unitsPerBox < 1 ? 24 : unitsPerBox;

    final baseUnitType =
        doc['base_unit_type']?.toString() ?? kBaseUnitUnidad;

    final costPerBoxCop = _intField(doc, 'costPerBoxCOP');
    final costPerBaseUnitCop = costPerBoxCop > 0 && effectiveUnitsPerBox > 0
        ? costPerBaseUnitFromPresentationCost(
            costPresentationCop: costPerBoxCop,
            referenceConversionFactor: effectiveUnitsPerBox,
          )
        : 0;

    final presentations = _buildSalePresentations(
      prices: prices,
      mode: mode,
      effectiveUnitsPerBox: effectiveUnitsPerBox,
    );

    final sellCold = _inferSellCold(prices, doc);
    final sellAmbient = _inferSellAmbient(prices, doc);

    final out = Map<String, dynamic>.from(doc);

    out['pricing_mode'] = modeStr;
    out['sell_cold'] = sellCold;
    out['sell_ambient'] = sellAmbient;
    out['base_unit_type'] = baseUnitType;

    if (costPerBaseUnitCop > 0) {
      out['cost_per_base_unit_cop'] = costPerBaseUnitCop;
    }
    out['cost_reference_template_id'] = 'caja';
    if (costPerBoxCop > 0) {
      out['cost_reference_input_cop'] = costPerBoxCop;
    }

    out['sale_presentations'] = presentations;

    return out;
  }

  static const _legacyFieldKeys = [
    'prices',
    'costPerBoxCOP',
    'targetMarginPercentAmbient',
    'targetMarginPercentCold',
  ];

  /// `true` when the doc is configurable but still stores legacy cost/price fields.
  static bool hasLegacyFieldsToRemove(Map<String, dynamic> doc) {
    if (needsMigration(doc)) return false;
    return _legacyFieldKeys.any((k) => doc.containsKey(k));
  }

  /// Patch to backfill v2 cost (if needed) and delete legacy fields.
  ///
  /// Returns `null` if the doc is not safe to clean (missing `sale_presentations`
  /// or no derivable cost base).
  static Map<String, dynamic>? buildLegacyCleanupPatch(Map<String, dynamic> doc) {
    if (needsMigration(doc) || !hasLegacyFieldsToRemove(doc)) return null;

    final presentations = doc['sale_presentations'];
    if (presentations is! List || presentations.isEmpty) return null;

    final unitsPerBox = _intField(doc, 'unitsPerBox', fallback: 24);
    final effectiveUnitsPerBox = unitsPerBox < 1 ? 24 : unitsPerBox;
    final baseUnitType =
        doc['base_unit_type']?.toString() ?? kBaseUnitUnidad;

    var costPerBase = _numField(doc, 'cost_per_base_unit_cop');
    final costPerBox = _intField(doc, 'costPerBoxCOP');
    if (costPerBase <= 0 && costPerBox > 0) {
      final factor = switch (baseUnitType) {
        kBaseUnitGramos => 1000,
        kBaseUnitMililitros => 1000,
        _ => effectiveUnitsPerBox,
      };
      costPerBase = costPerBaseUnitFromPresentationCost(
        costPresentationCop: costPerBox,
        referenceConversionFactor: factor,
      );
    }
    if (costPerBase <= 0) return null;

    final patch = <String, dynamic>{
      for (final key in _legacyFieldKeys) key: FieldValue.delete(),
    };

    if (_numField(doc, 'cost_per_base_unit_cop') <= 0) {
      patch['cost_per_base_unit_cop'] = costPerBase;
    }

    final refInput = _intField(doc, 'cost_reference_input_cop');
    if (refInput <= 0) {
      final refFactor = costReferenceConversionFactor(
        baseUnitType: baseUnitType,
        costReferenceTemplateId:
            doc['cost_reference_template_id']?.toString(),
        unitsPerBox: effectiveUnitsPerBox,
      );
      final derivedRef = presentationCostCop(
        costPerBaseUnitCop: costPerBase,
        conversionFactor: refFactor,
      );
      if (derivedRef > 0) {
        patch['cost_reference_input_cop'] = derivedRef;
      }
      if (doc['cost_reference_template_id'] == null) {
        patch['cost_reference_template_id'] = 'caja';
      }
    }

    return patch;
  }

  static num _numField(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return 0;
    if (v is num) return v;
    return num.tryParse(v.toString()) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // Pricing mode inference
  // ---------------------------------------------------------------------------

  static ProductPricingUiMode _inferPricingMode(Map<String, int> prices) {
    if (prices.isEmpty) return ProductPricingUiMode.dual;

    var hasCold = false;
    var hasAmbient = false;

    for (final entry in prices.entries) {
      if (entry.value <= 0) continue;
      final key = entry.key.toLowerCase();
      if (key.endsWith('_fria')) {
        hasCold = true;
      } else if (key.endsWith('_caliente')) {
        hasAmbient = true;
      }
    }

    if (hasCold && hasAmbient) {
      if (_allColdAmbientPairsEqual(prices)) {
        return ProductPricingUiMode.single;
      }
      return ProductPricingUiMode.dual;
    }
    if (hasCold) return ProductPricingUiMode.coldOnly;
    if (hasAmbient) return ProductPricingUiMode.ambientOnly;
    return ProductPricingUiMode.dual;
  }

  /// When every (unitType_fria, unitType_Caliente) pair has the same price,
  /// there is effectively a single pricing channel.
  static bool _allColdAmbientPairsEqual(Map<String, int> prices) {
    for (final unitKey in const ['unit', 'sixpack', 'box']) {
      final cold = prices['${unitKey}_fria'] ?? 0;
      final ambient = prices['${unitKey}_Caliente'] ?? 0;
      if (cold > 0 && ambient > 0 && cold != ambient) return false;
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Sale presentations
  // ---------------------------------------------------------------------------

  static const _legacyPresentations = [
    (id: 'unidad', name: 'Unidad', priceKey: 'unit', factor: 1),
    (id: 'sixpack', name: 'Sixpack', priceKey: 'sixpack', factor: 6),
  ];

  static List<Map<String, dynamic>> _buildSalePresentations({
    required Map<String, int> prices,
    required ProductPricingUiMode mode,
    required int effectiveUnitsPerBox,
  }) {
    final presentations = <Map<String, dynamic>>[];

    for (final def in _legacyPresentations) {
      final pres = _presentationMap(
        id: def.id,
        name: def.name,
        priceKey: def.priceKey,
        factor: def.factor,
        prices: prices,
        mode: mode,
      );
      if (pres != null) presentations.add(pres);
    }

    // Caja uses the product's unitsPerBox as conversion factor.
    final caja = _presentationMap(
      id: 'caja',
      name: 'Caja',
      priceKey: 'box',
      factor: effectiveUnitsPerBox,
      prices: prices,
      mode: mode,
    );
    if (caja != null) presentations.add(caja);

    return presentations;
  }

  /// Builds a single Firestore-ready presentation map, or `null` if no
  /// positive price exists for this unit type.
  static Map<String, dynamic>? _presentationMap({
    required String id,
    required String name,
    required String priceKey,
    required int factor,
    required Map<String, int> prices,
    required ProductPricingUiMode mode,
  }) {
    final cold = prices['${priceKey}_fria'] ?? 0;
    final ambient = prices['${priceKey}_Caliente'] ?? 0;

    if (cold <= 0 && ambient <= 0) return null;

    final map = <String, dynamic>{
      'id': id,
      'name': name,
      'conversion_factor': factor,
      'stock_quantity': 0,
    };

    switch (mode) {
      case ProductPricingUiMode.single:
        final price = cold > 0 ? cold : ambient;
        map['price_single_cop'] = price;
      case ProductPricingUiMode.coldOnly:
        map['price_cold_cop'] = cold;
      case ProductPricingUiMode.ambientOnly:
        map['price_ambient_cop'] = ambient;
      case ProductPricingUiMode.dual:
        map['price_cold_cop'] = cold;
        map['price_ambient_cop'] = ambient;
    }

    return map;
  }

  // ---------------------------------------------------------------------------
  // Sell flags inference from price map
  // ---------------------------------------------------------------------------

  static bool _inferSellCold(Map<String, int> prices, Map<String, dynamic> doc) {
    if (doc['sell_cold'] == true) return true;
    return prices.entries.any(
      (e) => e.key.toLowerCase().endsWith('_fria') && e.value > 0,
    );
  }

  static bool _inferSellAmbient(
    Map<String, int> prices,
    Map<String, dynamic> doc,
  ) {
    if (doc['sell_ambient'] == true) return true;
    return prices.entries.any(
      (e) => e.key.toLowerCase().endsWith('_caliente') && e.value > 0,
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static Map<String, int> _parsePrices(dynamic raw) {
    if (raw is! Map) return {};
    final out = <String, int>{};
    raw.forEach((key, value) {
      final k = key is String ? key : key.toString();
      if (value == null) return;
      if (value is int) {
        out[k] = value;
      } else if (value is num) {
        out[k] = value.toInt();
      } else {
        final parsed = int.tryParse(value.toString());
        if (parsed != null) out[k] = parsed;
      }
    });
    return out;
  }

  static int _intField(Map<String, dynamic> json, String key,
      {int fallback = 0}) {
    final v = json[key];
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }
}
