import 'package:punto_frio_donde_angel/core/utils/products/presentation_pricing_utils.dart';

/// Presentación de venta en el borrador del formulario Configurar Producto.
class SalePresentationModel {
  SalePresentationModel({
    required this.id,
    required this.name,
    required this.conversionFactor,
    this.barcode,
    this.priceSingleCop = 0,
    this.priceColdCop = 0,
    this.priceAmbientCop = 0,
    this.stockQuantity = 0,
    this.priceIsManualSingle = false,
    this.priceIsManualCold = false,
    this.priceIsManualAmbient = false,
  });

  final String id;
  final String name;
  final int conversionFactor;

  /// Código de barras opcional (EAN/UPC u otro); único por tenant si se define.
  final String? barcode;

  final int priceSingleCop;
  final int priceColdCop;
  final int priceAmbientCop;

  /// Si el usuario fijó el precio a mano (no recalcular al cambiar costo base).
  final bool priceIsManualSingle;
  final bool priceIsManualCold;
  final bool priceIsManualAmbient;

  /// Cantidad de esta presentación en inventario inicial (calculadora).
  int stockQuantity;

  int costPresentationCop(num costPerBaseUnitCop) => presentationCostCop(
    costPerBaseUnitCop: costPerBaseUnitCop,
    conversionFactor: conversionFactor,
  );

  SalePresentationModel copyWith({
    String? id,
    String? name,
    int? conversionFactor,
    String? barcode,
    int? priceSingleCop,
    int? priceColdCop,
    int? priceAmbientCop,
    int? stockQuantity,
    bool? priceIsManualSingle,
    bool? priceIsManualCold,
    bool? priceIsManualAmbient,
  }) {
    return SalePresentationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      conversionFactor: conversionFactor ?? this.conversionFactor,
      barcode: barcode ?? this.barcode,
      priceSingleCop: priceSingleCop ?? this.priceSingleCop,
      priceColdCop: priceColdCop ?? this.priceColdCop,
      priceAmbientCop: priceAmbientCop ?? this.priceAmbientCop,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      priceIsManualSingle: priceIsManualSingle ?? this.priceIsManualSingle,
      priceIsManualCold: priceIsManualCold ?? this.priceIsManualCold,
      priceIsManualAmbient: priceIsManualAmbient ?? this.priceIsManualAmbient,
    );
  }
}
