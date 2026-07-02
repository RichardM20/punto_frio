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

  /// Construye producto nuevo o actualización (`id` no vacío) con campos v2.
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
  }) {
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
      pricingMode: pricingModeFirestoreValue(pricingUiMode),
      costPerBaseUnitCop: costPerBaseUnitCop,
      costReferenceTemplateId: costReferenceTemplateId,
      costReferenceInputCop: costReferenceInputCop,
      salePresentations: List<SalePresentationModel>.from(presentations),
    );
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
    final factor = costReferenceConversionFactor(
      baseUnitType: product.baseUnitType,
      costReferenceTemplateId: product.costReferenceTemplateId,
      unitsPerBox: product.effectiveUnitsPerBox,
      salePresentations: product.salePresentations,
    );
    final inputCop = presentationCostCop(
      costPerBaseUnitCop: base,
      conversionFactor: factor,
    );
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
