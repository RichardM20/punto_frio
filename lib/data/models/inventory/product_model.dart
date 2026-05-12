/// Modelo que representa una Cerveza en el sistema de inventario.
///
/// Gestiona el stock en unidades (presentación mínima) y maneja diferentes
/// presentaciones (unidad, sixpack, caja) con precios variables según
/// temperatura (clima, fría).
library;

import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';

class ProductModel {
  final String id;
  final String name;
  final int stockUnits;
  final String? imageUrl;
  final int minimumThreshold;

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

  /// Crea una entidad de producto lista para inventario y ventas.
  ProductModel({
    required this.id,
    required this.name,
    required this.stockUnits,
    this.imageUrl,
    required this.minimumThreshold,
    this.unitsPerBox = 24,
    this.costPerBoxCOP = 0,
    this.targetMarginPercentAmbient = 0,
    this.targetMarginPercentCold = 0,
    required this.prices,
  });

  /// Normaliza unidades por caja para persistencia o lectura (legacy sin dato → 24).
  static int normalizeStoredUnitsPerBox(int raw) {
    if (raw < 1) return 24;
    if (raw > 999) return 999;
    return raw;
  }

  /// [unitsPerBox] ya normalizado para cálculos de stock y costos.
  int get effectiveUnitsPerBox => normalizeStoredUnitsPerBox(unitsPerBox);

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

  /// Costo COP por unidad mínima, derivado de [costPerBoxCOP] y [effectiveUnitsPerBox].
  int get costPerUnitFromBox =>
      costPerBoxCOP > 0 ? costPerBoxCOP ~/ effectiveUnitsPerBox : 0;

  /// Costo COP de una presentación (unidad / sixpack / caja según [unitsPerPresentation]).
  int costCOPForPresentation(UnitType presentation) =>
      costPerUnitFromBox * unitsPerPresentation(presentation);

  /// Margen bruto COP para un precio de venta y una presentación concreta.
  int grossMarginCOP(UnitType presentation, int salePriceCOP) =>
      salePriceCOP - costCOPForPresentation(presentation);

  /// Obtiene el precio según la presentación y temperature.
  ///
  /// [presentation]: 'unidad', 'sixpack', 'caja'
  /// [esFria]: true para temperature fría, false para clima
  ///
  /// Retorna el precio en COP o 0 si la combinación no existe.
  int getPrice(UnitType presentation, bool esFria) {
    final temperature = esFria ? 'fria' : 'Caliente';
    final key = '${presentation.value}_$temperature';
    return prices[key] ?? 0;
  }

  /// Calcula cuántas unidades se deben descontar del stock
  /// según la presentación y cantidad vendida.
  ///
  /// [presentation]: 'unidad', 'sixpack', 'caja'
  /// [cantidadVendida]: cantidad de presentationes vendidas
  ///
  /// Retorna la cantidad de unidades a descontar del stock.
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

    return ProductModel(
      id: idData,
      name: name,
      stockUnits: _intField(json, 'stockUnits'),
      imageUrl: imageUrl,
      minimumThreshold: _intField(json, 'minimumThreshold'),
      unitsPerBox: normalizeStoredUnitsPerBox(_intField(json, 'unitsPerBox')),
      costPerBoxCOP: _intField(json, 'costPerBoxCOP'),
      targetMarginPercentAmbient: _intField(json, 'targetMarginPercentAmbient'),
      targetMarginPercentCold: _intField(json, 'targetMarginPercentCold'),
      prices: _pricesFromFirestore(json['prices']),
    );
  }

  /// Convierte la instancia a un mapa para guardar en Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'stockUnits': stockUnits,
      'imageUrl': imageUrl,
      'minimumThreshold': minimumThreshold,
      'unitsPerBox': effectiveUnitsPerBox,
      'costPerBoxCOP': costPerBoxCOP,
      'targetMarginPercentAmbient': targetMarginPercentAmbient,
      'targetMarginPercentCold': targetMarginPercentCold,
      'prices': prices,
    };
  }

  /// Crea una copia de este producto con valores opcionales modificados.
  ProductModel copyWith({
    String? id,
    String? name,
    int? stockUnits,
    String? imageUrl,
    int? minimumThreshold,
    int? unitsPerBox,
    int? costPerBoxCOP,
    int? targetMarginPercentAmbient,
    int? targetMarginPercentCold,
    Map<String, int>? prices,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      stockUnits: stockUnits ?? this.stockUnits,
      imageUrl: imageUrl ?? this.imageUrl,
      minimumThreshold: minimumThreshold ?? this.minimumThreshold,
      unitsPerBox: unitsPerBox ?? this.unitsPerBox,
      costPerBoxCOP: costPerBoxCOP ?? this.costPerBoxCOP,
      targetMarginPercentAmbient:
          targetMarginPercentAmbient ?? this.targetMarginPercentAmbient,
      targetMarginPercentCold:
          targetMarginPercentCold ?? this.targetMarginPercentCold,
      prices: prices ?? this.prices,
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
          stockUnits == other.stockUnits &&
          imageUrl == other.imageUrl &&
          minimumThreshold == other.minimumThreshold &&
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
      stockUnits.hashCode ^
      imageUrl.hashCode ^
      minimumThreshold.hashCode ^
      unitsPerBox.hashCode ^
      costPerBoxCOP.hashCode ^
      targetMarginPercentAmbient.hashCode ^
      targetMarginPercentCold.hashCode ^
      prices.hashCode;
}
