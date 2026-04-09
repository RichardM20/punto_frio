/// Modelo que representa una Cerveza en el sistema de inventario.
///
/// Gestiona el stock en unidades (presentación mínima) y maneja diferentes
/// presentaciones (unidad, sixpack, caja) con precios variables según
/// temperatura (clima, fría).
library;

import 'presentation_enum.dart';

class ProductModel {
  final String id;
  final String name;
  final int stockUnits;
  final String? imageUrl;
  final int minimumThreshold;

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
    required this.prices,
  });

  /// Obtiene el precio según la presentación y temperature.
  ///
  /// [presentation]: 'unidad', 'sixpack', 'caja'
  /// [esFria]: true para temperature fría, false para clima
  ///
  /// Retorna el precio en COP o 0 si la combinación no existe.
  int getPrice(UnitType presentation, bool esFria) {
    final temperature = esFria ? 'fria' : 'clima';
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
    final multiplier = _getMultiplier(presentation);
    return cantidadVendida * multiplier;
  }

  /// Gets the multiplier of units per presentation.
  int _getMultiplier(UnitType presentation) {
    return presentation.multiplier;
  }

  /// Indica si el producto está cerca de agotarse con umbral fijo básico.
  bool get hasLowStock => stockUnits < 12;

  /// Cajas completas (24 unidades) que representan el stock actual.
  int get stockBoxes => stockUnits ~/ 24;

  /// Sixpacks completos del remanente tras descontar cajas (cada sixpack = 6 unidades).
  int get stockSixpacks => (stockUnits % 24) ~/ 6;

  /// Unidades sueltas tras agrupar cajas y sixpacks (0..5).
  int get stockLooseUnits => stockUnits % 6;

  /// Prioriza [minimumThreshold]: si es positivo, bajo mínimo es [isStockLow]; si es 0, usa [hasLowStock].
  bool get needsRestock =>
      minimumThreshold > 0 ? isStockLow() : hasLowStock;

  /// Crea una instancia de ProductModel desde datos de Firestore.
  factory ProductModel.fromFirestore(Map<String, dynamic> json, String idData) {
    return ProductModel(
      id: idData,
      name: (json['name'] ?? '') as String,
      stockUnits: json['stockUnits'] as int? ?? 0,
      imageUrl: json['imageUrl'] as String?,
      minimumThreshold: json['minimumThreshold'] as int? ?? 0,
      prices: Map<String, int>.from(
        (json['prices'] as Map<String, dynamic>?) ?? {},
      ),
    );
  }

  /// Convierte la instancia a un mapa para guardar en Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'stockUnits': stockUnits,
      'imageUrl': imageUrl,
      'minimumThreshold': minimumThreshold,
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
    Map<String, int>? prices,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      stockUnits: stockUnits ?? this.stockUnits,
      imageUrl: imageUrl ?? this.imageUrl,
      minimumThreshold: minimumThreshold ?? this.minimumThreshold,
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
          prices == other.prices;

  /// Genera hash consistente con los campos comparados en `==`.
  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      stockUnits.hashCode ^
      imageUrl.hashCode ^
      minimumThreshold.hashCode ^
      prices.hashCode;
}
