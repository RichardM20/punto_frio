import 'package:punto_frio_donde_angel/core/catalog/product_category_catalog.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/utils/products/presentation_pricing_utils.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/widgets/add_presentation/presentation_template_catalog.dart';

/// Arma [ProductModel] listo para [ProductRepository.saveProduct] desde el borrador
/// de [ProductConfigureController] (Fase 1 configurable).
class ConfigurableProductMapper {
  ConfigurableProductMapper._();

  /// Construye producto nuevo o actualización (`id` no vacío) con campos v2 + legacy.
  static ProductModel fromConfigureDraft({
    required String? productId,
    required String name,
    required String description,
    required String categoryId,
    required String? categoryOtherLabel,
    required String baseUnitType,
    required bool sellCold,
    required bool sellAmbient,
    required ProductPricingUiMode pricingUiMode,
    required num costPerBaseUnitCop,
    required String costReferenceTemplateId,
    required int costReferenceInputCop,
    required int unitsPerBox,
    required List<SalePresentationModel> presentations,
    required int stockUnits,
    required int minimumThreshold,
    String? barcode,
  }) {
    final mode = pricingUiMode;
    final prices = legacyPricesFromPresentations(presentations, mode);
    final margins = _targetMarginsFromPresentations(
      presentations,
      mode,
      costPerBaseUnitCop,
    );

    return ProductModel(
      id: productId?.trim() ?? '',
      name: name.trim(),
      description: description.trim(),
      stockUnits: stockUnits,
      minimumThreshold: minimumThreshold,
      unitsPerBox: unitsPerBox,
      categoryId: categoryId,
      categoryOtherLabel: categoryId == kCategoryIdOtros
          ? categoryOtherLabel?.trim()
          : null,
      baseUnitType: baseUnitType,
      sellCold: sellCold,
      sellAmbient: sellAmbient,
      pricingMode: pricingModeFirestoreValue(mode),
      costPerBaseUnitCop: costPerBaseUnitCop,
      costReferenceTemplateId: costReferenceTemplateId,
      costReferenceInputCop: costReferenceInputCop,
      salePresentations: List<SalePresentationModel>.from(presentations),
      costPerBoxCOP: _legacyCostPerBoxCop(
        baseUnitType: baseUnitType,
        costPerBaseUnitCop: costPerBaseUnitCop,
        unitsPerBox: unitsPerBox,
      ),
      targetMarginPercentAmbient: margins.ambient,
      targetMarginPercentCold: margins.cold,
      prices: prices,
      barcode: _normalizeBarcode(barcode),
    );
  }

  static String? _normalizeBarcode(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int _legacyCostPerBoxCop({
    required String baseUnitType,
    required num costPerBaseUnitCop,
    required int unitsPerBox,
  }) {
    if (costPerBaseUnitCop <= 0) return 0;
    final factor = switch (baseUnitType) {
      kBaseUnitGramos => 1000,
      kBaseUnitMililitros => 1000,
      _ => unitsPerBox < 1 ? 24 : unitsPerBox,
    };
    return presentationCostCop(
      costPerBaseUnitCop: costPerBaseUnitCop,
      conversionFactor: factor,
    );
  }

  static ({int ambient, int cold}) _targetMarginsFromPresentations(
    List<SalePresentationModel> presentations,
    ProductPricingUiMode mode,
    num costPerBaseUnitCop,
  ) {
    var ambient = 0;
    var cold = 0;
    for (final p in presentations) {
      final cost = presentationCostCop(
        costPerBaseUnitCop: costPerBaseUnitCop,
        conversionFactor: p.conversionFactor,
      );
      if (cost <= 0) continue;
      switch (mode) {
        case ProductPricingUiMode.single:
          final price = p.priceSingleCop;
          if (price > 0) {
            final m = marginPercentFromSalePrice(
              salePriceCop: price,
              costPresentationCop: cost,
            );
            ambient = m;
            cold = m;
          }
        case ProductPricingUiMode.coldOnly:
          if (p.priceColdCop > 0) {
            cold = marginPercentFromSalePrice(
              salePriceCop: p.priceColdCop,
              costPresentationCop: cost,
            );
          }
        case ProductPricingUiMode.ambientOnly:
          if (p.priceAmbientCop > 0) {
            ambient = marginPercentFromSalePrice(
              salePriceCop: p.priceAmbientCop,
              costPresentationCop: cost,
            );
          }
        case ProductPricingUiMode.dual:
          if (p.priceColdCop > 0) {
            cold = marginPercentFromSalePrice(
              salePriceCop: p.priceColdCop,
              costPresentationCop: cost,
            );
          }
          if (p.priceAmbientCop > 0) {
            ambient = marginPercentFromSalePrice(
              salePriceCop: p.priceAmbientCop,
              costPresentationCop: cost,
            );
          }
      }
    }
    return (ambient: ambient, cold: cold);
  }

  /// Mapea nombres de plantilla conocidos a llaves legacy `unit` / `sixpack` / `box`.
  static Map<String, int> legacyPricesFromPresentations(
    List<SalePresentationModel> presentations,
    ProductPricingUiMode mode,
  ) {
    final prices = <String, int>{};
    for (final p in presentations) {
      final unitKey = _legacyUnitKeyForPresentationName(p.name);
      if (unitKey == null) continue;
      switch (mode) {
        case ProductPricingUiMode.single:
          final price = p.priceSingleCop;
          if (price <= 0) continue;
          prices['${unitKey}_Caliente'] = price;
          prices['${unitKey}_fria'] = price;
        case ProductPricingUiMode.coldOnly:
          if (p.priceColdCop > 0) {
            prices['${unitKey}_fria'] = p.priceColdCop;
          }
        case ProductPricingUiMode.ambientOnly:
          if (p.priceAmbientCop > 0) {
            prices['${unitKey}_Caliente'] = p.priceAmbientCop;
          }
        case ProductPricingUiMode.dual:
          if (p.priceColdCop > 0) {
            prices['${unitKey}_fria'] = p.priceColdCop;
          }
          if (p.priceAmbientCop > 0) {
            prices['${unitKey}_Caliente'] = p.priceAmbientCop;
          }
      }
    }
    return prices;
  }

  static String? _legacyUnitKeyForPresentationName(String name) {
    final n = name.trim().toLowerCase();
    if (n.contains('sixpack')) return 'sixpack';
    if (n.contains('caja')) return 'box';
    if (n.contains('unidad') || n == 'unit') return 'unit';
    if (n.contains('docena')) return 'box';
    return null;
  }

  /// Infiere plantilla y costo ingresado si el doc no trae referencia (docs antiguos).
  static ({String templateId, int inputCop}) inferCostReference({
    required ProductModel product,
  }) {
    final storedId = product.costReferenceTemplateId?.trim();
    final storedCop = product.costReferenceInputCop;
    if (storedId != null &&
        storedId.isNotEmpty &&
        storedCop > 0 &&
        product.costPerBaseUnitCop > 0) {
      return (
        templateId: normalizeCostReferenceTemplateId(
          baseUnitType: product.baseUnitType,
          templateId: storedId,
          unitsPerBox: product.effectiveUnitsPerBox,
        ),
        inputCop: storedCop,
      );
    }
    final base = product.costPerBaseUnitCop;
    if (base <= 0) {
      return (
        templateId: normalizeCostReferenceTemplateId(
          baseUnitType: product.baseUnitType,
          templateId: null,
          unitsPerBox: product.effectiveUnitsPerBox,
        ),
        inputCop: 0,
      );
    }
    final factor = switch (product.baseUnitType) {
      kBaseUnitGramos => 1000,
      kBaseUnitMililitros => 1000,
      _ => product.effectiveUnitsPerBox,
    };
    final inputCop = (base * factor).round();
    final inferred = product.baseUnitType == kBaseUnitUnidad &&
            factor == product.effectiveUnitsPerBox
        ? kPresentationTemplateCaja
        : switch (product.baseUnitType) {
            kBaseUnitGramos => 'gramos',
            kBaseUnitMililitros => 'mililitros',
            _ => 'unidad',
          };
    return (
      templateId: normalizeCostReferenceTemplateId(
        baseUnitType: product.baseUnitType,
        templateId: inferred,
        unitsPerBox: product.effectiveUnitsPerBox,
      ),
      inputCop: inputCop,
    );
  }
}
