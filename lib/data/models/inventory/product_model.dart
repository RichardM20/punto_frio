/// Modelo que representa una Cerveza en el sistema de inventario.
///
/// Gestiona el stock en unidades (presentación mínima) y maneja diferentes
/// presentaciones (unidad, sixpack, caja) con precios variables según
/// temperatura (clima, fría).
library;

import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_category_catalog.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_firestore.dart';
import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

class ProductModel {
  final String id;
  final String name;

  /// Descripción opcional (productos configurables Fase 1).
  final String description;

  final int stockUnits;
  final String? imageUrl;
  final int minimumThreshold;

  /// Catálogo Fase 1 (`category_id` en Firestore).
  final String categoryId;

  /// Solo si [categoryId] == [kCategoryIdOtros].
  final String? categoryOtherLabel;

  /// `unidad` | `gramos` | `mililitros`.
  final String baseUnitType;

  final bool sellCold;
  final bool sellAmbient;

  /// `single` | `cold_only` | `ambient_only` | `dual`; null en docs legacy sin campo.
  final String? pricingMode;

  /// Costo de 1 unidad base (und / g / ml); 0 si solo legacy `costPerBoxCOP`.
  final num costPerBaseUnitCop;

  /// Plantilla sobre la que se ingresó el costo (`unidad`, `caja`, …); round-trip edición.
  final String? costReferenceTemplateId;

  /// Costo COP en la presentación de referencia (antes de normalizar a base).
  final int costReferenceInputCop;

  /// Presentaciones de venta embebidas; vacío en productos legacy solo `prices`.
  final List<SalePresentationModel> salePresentations;

  /// Cuántas **unidades mínimas** equivalen a una **caja** para este producto (típ. 24; puede ser 12, 30, etc.).
  ///
  /// Se persiste en Firestore; documentos sin campo se tratan como **24**. Rango permitido **1..999**.
  final int unitsPerBox;

  /// Costo de adquisición referencial por **una caja** ([unitsPerBox] unidades) en COP.
  ///
  /// El costo por unidad base usado para márgenes es [costPerUnitFromBox] (`~/` [effectiveUnitsPerBox]).
  /// Tras una compra, puede actualizarse en transacción vía promedio ponderado
  /// (`maybeWeightedPricingAfterPurchase` en `weighted_average_pricing.dart`).
  final int costPerBoxCOP;

  /// Porcentaje de **margen bruto sobre el precio de venta** (columna Caliente): `(P − costo) / P`.
  ///
  /// Ej.: `30` → el 30 % del precio sugerido es ganancia; `P = costo / (1 − 0,30)`. Ver [suggestedPriceFromCostAndMarginPercent].
  final int targetMarginPercentAmbient;

  /// Igual que [targetMarginPercentAmbient] para la columna **fría**.
  final int targetMarginPercentCold;

  /// Mapa de precios en COP (Pesos Colombianos)
  /// Estructura: "presentation_temperature" => precio
  /// Ejemplo: "unidad_fria" => 5000, "sixpack_clima" => 28000
  final Map<String, int> prices;

  /// Código de barras opcional (EAN/UPC u otro); único por tenant si se define.
  final String? barcode;

  /// Crea una entidad de producto lista para inventario y ventas.
  ProductModel({
    required this.id,
    required this.name,
    this.description = '',
    this.barcode,
    required this.stockUnits,
    this.imageUrl,
    required this.minimumThreshold,
    this.categoryId = kCategoryIdOtros,
    this.categoryOtherLabel,
    this.baseUnitType = kBaseUnitUnidad,
    this.sellCold = false,
    this.sellAmbient = false,
    this.pricingMode,
    this.costPerBaseUnitCop = 0,
    this.costReferenceTemplateId,
    this.costReferenceInputCop = 0,
    this.salePresentations = const [],
    this.unitsPerBox = 24,
    this.costPerBoxCOP = 0,
    this.targetMarginPercentAmbient = 0,
    this.targetMarginPercentCold = 0,
    required this.prices,
  });

  /// Always `true` after the legacy→configurable migration batch.
  ///
  /// Retained for backward-compatible reads of historical documents; new code
  /// should not branch on this getter.
  @Deprecated('All products are configurable after migration; remove branches.')
  bool get isConfigurableProduct =>
      pricingMode != null && pricingMode!.trim().isNotEmpty;

  /// Modo de UI derivado de campos persistidos.
  ProductPricingUiMode get pricingUiMode => pricingUiModeFromFirestore(
    pricingMode: pricingMode,
    sellCold: sellCold,
    sellAmbient: sellAmbient,
  );

  /// Normaliza unidades por caja para persistencia o lectura (legacy sin dato → 24).
  static int normalizeStoredUnitsPerBox(int raw) {
    if (raw < 1) return 24;
    if (raw > 999) return 999;
    return raw;
  }

  /// [unitsPerBox] ya normalizado para cálculos de stock y costos.
  int get effectiveUnitsPerBox => normalizeStoredUnitsPerBox(unitsPerBox);

  /// Factor para convertir entre `costPerBoxCOP` y `costPerBaseUnitCop`.
  ///
  /// Para gramos/mililitros se fija en 1000 (1 kg / 1 L); para unidad usa
  /// [effectiveUnitsPerBox]. Debe coincidir con la lógica de
  /// `ConfigurableProductMapper._legacyCostPerBoxCop`.
  int get legacyBoxConversionFactor => switch (baseUnitType) {
    kBaseUnitGramos => 1000,
    kBaseUnitMililitros => 1000,
    _ => effectiveUnitsPerBox,
  };

  /// Unidades físicas que representa [presentation] en **este** producto (caja usa [effectiveUnitsPerBox]).
  int unitsPerPresentation(UnitType presentation) {
    if (presentation == UnitType.box) return effectiveUnitsPerBox;
    return presentation.multiplier;
  }

  /// Ajusta un precio bruto en COP **hacia arriba** a un valor “redondo” para mostrar al público.
  ///
  /// - Si [rawCOP] es menor que 1000 → siguiente múltiplo de **100** (ej. 857 → 900).
  /// - Si [rawCOP] es mayor o igual a 1000 → siguiente múltiplo de **1000** (ej. 1897 → 2000).
  static int roundSuggestedPriceCOPUp(int rawCOP) {
    if (rawCOP <= 0) return 0;
    if (rawCOP < 1000) {
      return ((rawCOP + 99) ~/ 100) * 100;
    }
    return ((rawCOP + 999) ~/ 1000) * 1000;
  }

  /// Precio de venta sugerido (COP) si el margen bruto sobre **P** es [marginPercent]/100:
  /// **`P = costo / (1 − marginPercent/100)`**, entero; luego [roundSuggestedPriceCOPUp].
  ///
  /// Retorna `0` si [costCOP] ≤ 0, [marginPercent] es negativo o **≥ 100** (denominador nulo o no positivo).
  static int suggestedPriceFromCostAndMarginPercent(
    int costCOP,
    int marginPercent,
  ) {
    if (costCOP <= 0 || marginPercent < 0 || marginPercent >= 100) return 0;
    final den = 100 - marginPercent;
    final raw = (costCOP * 100 + den ~/ 2) ~/ den;
    return roundSuggestedPriceCOPUp(raw);
  }

  /// Precio sugerido para una presentación y temperatura fría o Caliente, usando costos y % guardados.
  int suggestedPriceForPresentation(
    UnitType presentation, {
    required bool cold,
  }) {
    final cost = costCOPForPresentation(presentation);
    final m = cold ? targetMarginPercentCold : targetMarginPercentAmbient;
    return suggestedPriceFromCostAndMarginPercent(cost, m);
  }

  /// Valor de inventario en COP: [stockUnits] × [costPerUnitFromBox].
  int get inventoryValueCop => stockUnits * costPerUnitFromBox;

  /// Costo COP por unidad mínima: [costPerBaseUnitCop] si configurable, si no legacy.
  int get costPerUnitFromBox {
    if (costPerBaseUnitCop > 0) {
      return costPerBaseUnitCop is int
          ? costPerBaseUnitCop as int
          : costPerBaseUnitCop.round();
    }
    return costPerBoxCOP > 0 ? costPerBoxCOP ~/ effectiveUnitsPerBox : 0;
  }

  /// Costo COP de una presentación (unidad / sixpack / caja según [unitsPerPresentation]).
  int costCOPForPresentation(UnitType presentation) =>
      costPerUnitFromBox * unitsPerPresentation(presentation);

  /// Margen bruto COP para un precio de venta y una presentación concreta.
  int grossMarginCOP(UnitType presentation, int salePriceCOP) =>
      salePriceCOP - costCOPForPresentation(presentation);

  /// Legacy bridge: reads from the `prices` map. New code should use
  /// `salePresentations` directly via `salePriceCopForPresentation`.
  @Deprecated('Use salePresentations + salePriceCopForPresentation instead.')
  int getPrice(UnitType presentation, bool esFria) {
    final temperature = esFria ? 'fria' : 'Caliente';
    final key = '${presentation.value}_$temperature';
    return prices[key] ?? 0;
  }

  /// Legacy: use `cartLineUnitsToDeduct` with `presentationConversionFactor` instead.
  @Deprecated('Use cartLineUnitsToDeduct / presentationConversionFactor.')
  int calculateStockDiscount(UnitType presentation, int cantidadVendida) {
    return cantidadVendida * unitsPerPresentation(presentation);
  }

  /// Indica si el producto está cerca de agotarse con umbral fijo básico.
  bool get hasLowStock => stockUnits < 12;

  /// Cajas completas ([effectiveUnitsPerBox] u. cada una) que representan el stock actual.
  int get stockBoxes => stockUnits ~/ effectiveUnitsPerBox;

  /// Sixpacks completos del remanente tras descontar cajas (cada sixpack = 6 unidades).
  int get stockSixpacks => (stockUnits % effectiveUnitsPerBox) ~/ 6;

  /// Unidades sueltas tras agrupar cajas y sixpacks (0..5).
  int get stockLooseUnits => stockUnits % 6;

  /// Prioriza [minimumThreshold]: si es positivo, bajo mínimo es [isStockLow]; si es 0, usa [hasLowStock].
  bool get needsRestock => minimumThreshold > 0 ? isStockLow() : hasLowStock;

  /// Entero desde Firestore (web suele devolver [double] para números enteros).
  static int _intField(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  /// Mapa `prices` tolerante a tipos mixtos y datos legacy.
  static Map<String, int> _pricesFromFirestore(dynamic raw) {
    if (raw is! Map) return {};
    final out = <String, int>{};
    raw.forEach((key, value) {
      final k = key is String ? key : key.toString();
      if (value == null) {
        out[k] = 0;
        return;
      }
      if (value is int) {
        out[k] = value;
        return;
      }
      if (value is num) {
        out[k] = value.toInt();
        return;
      }
      out[k] = int.tryParse(value.toString()) ?? 0;
    });
    return out;
  }

  /// Crea una instancia de ProductModel desde datos de Firestore.
  factory ProductModel.fromFirestore(Map<String, dynamic> json, String idData) {
    final nameRaw = json['name'];
    final name = nameRaw is String ? nameRaw : (nameRaw?.toString() ?? '');
    final imageRaw = json['imageUrl'];
    final imageUrl = imageRaw is String ? imageRaw : imageRaw?.toString();

    final sellCold = json['sell_cold'] == true;
    final sellAmbient = json['sell_ambient'] == true;
    final pricingModeRaw = json['pricing_mode']?.toString();
    final mode = pricingUiModeFromFirestore(
      pricingMode: pricingModeRaw,
      sellCold: sellCold,
      sellAmbient: sellAmbient,
    );
    final costPerBase = _numField(json, 'cost_per_base_unit_cop');

    return ProductModel(
      id: idData,
      name: name,
      description: json['description']?.toString() ?? '',
      stockUnits: _intField(json, 'stockUnits'),
      imageUrl: imageUrl,
      minimumThreshold: _intField(json, 'minimumThreshold'),
      categoryId: json['category_id']?.toString() ?? 'cervezas',
      categoryOtherLabel: json['category_other_label']?.toString(),
      baseUnitType: json['base_unit_type']?.toString() ?? kBaseUnitUnidad,
      sellCold: sellCold,
      sellAmbient: sellAmbient,
      pricingMode: pricingModeRaw,
      costPerBaseUnitCop: costPerBase,
      costReferenceTemplateId:
          json['cost_reference_template_id']?.toString(),
      costReferenceInputCop: _intField(json, 'cost_reference_input_cop'),
      salePresentations: salePresentationsFromFirestore(
        json['sale_presentations'],
        mode,
      ),
      unitsPerBox: normalizeStoredUnitsPerBox(_intField(json, 'unitsPerBox')),
      costPerBoxCOP: _intField(json, 'costPerBoxCOP'),
      targetMarginPercentAmbient: _intField(json, 'targetMarginPercentAmbient'),
      targetMarginPercentCold: _intField(json, 'targetMarginPercentCold'),
      prices: _pricesFromFirestore(json['prices']),
      barcode: _optionalTrimmedString(json['barcode']),
    );
  }

  static String? _optionalTrimmedString(dynamic raw) {
    if (raw == null) return null;
    final s = raw is String ? raw.trim() : raw.toString().trim();
    return s.isEmpty ? null : s;
  }

  static num _numField(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return 0;
    if (v is num) return v;
    return num.tryParse(v.toString()) ?? 0;
  }

  /// Convierte la instancia a un mapa para guardar en Firestore.
  Map<String, dynamic> toFirestore() {
    final mode = pricingUiMode;
    final saleMaps = salePresentations
        .map((p) => salePresentationToFirestore(p, mode))
        .toList();

    return {
      'name': name,
      'description': description.isEmpty ? null : description,
      'stockUnits': stockUnits,
      'imageUrl': imageUrl,
      'minimumThreshold': minimumThreshold,
      'category_id': categoryId,
      if (categoryId == kCategoryIdOtros &&
          categoryOtherLabel != null &&
          categoryOtherLabel!.trim().isNotEmpty)
        'category_other_label': categoryOtherLabel!.trim(),
      'base_unit_type': baseUnitType,
      'sell_cold': sellCold,
      'sell_ambient': sellAmbient,
      if (pricingMode != null) 'pricing_mode': pricingMode,
      if (costPerBaseUnitCop > 0) 'cost_per_base_unit_cop': costPerBaseUnitCop,
      if (costReferenceTemplateId != null &&
          costReferenceTemplateId!.trim().isNotEmpty)
        'cost_reference_template_id': costReferenceTemplateId!.trim(),
      if (costReferenceInputCop > 0)
        'cost_reference_input_cop': costReferenceInputCop,
      if (saleMaps.isNotEmpty) 'sale_presentations': saleMaps,
      'unitsPerBox': effectiveUnitsPerBox,
      'costPerBoxCOP': costPerBoxCOP,
      'targetMarginPercentAmbient': targetMarginPercentAmbient,
      'targetMarginPercentCold': targetMarginPercentCold,
      'prices': prices,
      if (barcode != null && barcode!.trim().isNotEmpty)
        'barcode': barcode!.trim(),
    };
  }

  /// Crea una copia de este producto con valores opcionales modificados.
  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    int? stockUnits,
    String? imageUrl,
    int? minimumThreshold,
    String? categoryId,
    String? categoryOtherLabel,
    String? baseUnitType,
    bool? sellCold,
    bool? sellAmbient,
    String? pricingMode,
    num? costPerBaseUnitCop,
    String? costReferenceTemplateId,
    int? costReferenceInputCop,
    List<SalePresentationModel>? salePresentations,
    int? unitsPerBox,
    int? costPerBoxCOP,
    int? targetMarginPercentAmbient,
    int? targetMarginPercentCold,
    Map<String, int>? prices,
    String? barcode,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      stockUnits: stockUnits ?? this.stockUnits,
      imageUrl: imageUrl ?? this.imageUrl,
      minimumThreshold: minimumThreshold ?? this.minimumThreshold,
      categoryId: categoryId ?? this.categoryId,
      categoryOtherLabel: categoryOtherLabel ?? this.categoryOtherLabel,
      baseUnitType: baseUnitType ?? this.baseUnitType,
      sellCold: sellCold ?? this.sellCold,
      sellAmbient: sellAmbient ?? this.sellAmbient,
      pricingMode: pricingMode ?? this.pricingMode,
      costPerBaseUnitCop: costPerBaseUnitCop ?? this.costPerBaseUnitCop,
      costReferenceTemplateId:
          costReferenceTemplateId ?? this.costReferenceTemplateId,
      costReferenceInputCop:
          costReferenceInputCop ?? this.costReferenceInputCop,
      salePresentations: salePresentations ?? this.salePresentations,
      unitsPerBox: unitsPerBox ?? this.unitsPerBox,
      costPerBoxCOP: costPerBoxCOP ?? this.costPerBoxCOP,
      targetMarginPercentAmbient:
          targetMarginPercentAmbient ?? this.targetMarginPercentAmbient,
      targetMarginPercentCold:
          targetMarginPercentCold ?? this.targetMarginPercentCold,
      prices: prices ?? this.prices,
      barcode: barcode ?? this.barcode,
    );
  }

  /// Verifica si el stock está por debajo del umbral mínimo.
  bool isStockLow() => stockUnits < minimumThreshold;

  /// Retorna una representación legible para depuración.
  @override
  String toString() =>
      'ProductModel(id: $id, name: $name, stock: $stockUnits, umbral: $minimumThreshold)';

  /// Compara dos productos por contenido.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          stockUnits == other.stockUnits &&
          imageUrl == other.imageUrl &&
          minimumThreshold == other.minimumThreshold &&
          categoryId == other.categoryId &&
          categoryOtherLabel == other.categoryOtherLabel &&
          baseUnitType == other.baseUnitType &&
          sellCold == other.sellCold &&
          sellAmbient == other.sellAmbient &&
          pricingMode == other.pricingMode &&
          costPerBaseUnitCop == other.costPerBaseUnitCop &&
          salePresentations == other.salePresentations &&
          unitsPerBox == other.unitsPerBox &&
          costPerBoxCOP == other.costPerBoxCOP &&
          targetMarginPercentAmbient == other.targetMarginPercentAmbient &&
          targetMarginPercentCold == other.targetMarginPercentCold &&
          prices == other.prices;

  /// Genera hash consistente con los campos comparados en `==`.
  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      description.hashCode ^
      stockUnits.hashCode ^
      imageUrl.hashCode ^
      minimumThreshold.hashCode ^
      categoryId.hashCode ^
      categoryOtherLabel.hashCode ^
      baseUnitType.hashCode ^
      sellCold.hashCode ^
      sellAmbient.hashCode ^
      pricingMode.hashCode ^
      costPerBaseUnitCop.hashCode ^
      salePresentations.hashCode ^
      unitsPerBox.hashCode ^
      costPerBoxCOP.hashCode ^
      targetMarginPercentAmbient.hashCode ^
      targetMarginPercentCold.hashCode ^
      prices.hashCode;

  /// Crea un producto vacío para crear nuevos productos.
  static ProductModel empty() {
    return ProductModel(
      id: '',
      name: '',
      stockUnits: 0,
      minimumThreshold: 0,
      unitsPerBox: 24,
      costPerBoxCOP: 0,
      targetMarginPercentAmbient: 0,
      targetMarginPercentCold: 0,
      prices: {},
    );
  }
}
