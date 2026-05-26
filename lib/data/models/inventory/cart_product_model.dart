import 'package:punto_frio_donde_angel/core/utils/products/cart_line_quantity_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/configurable_sale_line_utils.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Modelo de línea de carrito para ventas o compras.
///
/// Encapsula la configuración de presentación/temperatura y la cantidad para
/// poder calcular subtotal y movimiento real de inventario en `stockUnits`.
///
/// En configurable con presentación factor 1 en base ml/g, [quantity] es ml/g (p. ej. 150).
/// Con presentación «Litro» (factor 1000), [quantity] son litros. Legacy: presentaciones cerveza.
class CartItemModel {
  final ProductModel product;
  UnitType unitType;
  Temperature temperature;
  int quantity;
  int? cost; // Nuevo campo para el costo de compra
  String paymentMethod; // metodo de pago (cash, bank, etc.)
  String financialAccountId; // id de la cuenta financiera
  String financialAccountName; // nombre de la cuenta financiera

  /// Id de `sale_presentations[]` cuando el producto es configurable.
  final String? salePresentationId;

  /// Nombre de presentación para UI e historial.
  final String? presentationDisplayName;

  /// Factor a unidad base de inventario (`stockUnits`).
  final int? presentationConversionFactor;

  /// Precio COP de la presentación de venta (para `conversion_factor` unidades base).
  final int? unitPriceCop;

  /// Crea un ítem de carrito con su configuración comercial.
  CartItemModel({
    required this.product,
    required this.unitType,
    required this.temperature,
    this.quantity = 1,
    this.cost,
    this.paymentMethod = '',
    this.financialAccountId = '',
    this.financialAccountName = '',
    this.salePresentationId,
    this.presentationDisplayName,
    this.presentationConversionFactor,
    this.unitPriceCop,
  });

  /// Línea configurable (`sale_presentations`).
  bool get isConfigurableLine =>
      salePresentationId != null &&
      salePresentationId!.isNotEmpty &&
      unitPriceCop != null &&
      presentationConversionFactor != null;

  /// [quantity] interpretada en ml/g (no en presentaciones).
  bool get quantityUsesBaseUnits => cartQuantityUsesBaseUnits(this);

  /// Retorna la llave de precio usada en el mapa de precios del producto (legacy).
  String get priceKey => '${unitType.value}_${temperature.value}';

  /// Subtotal COP de la línea.
  int get subtotal => cartLineSubtotalCop(this);

  /// Etiqueta de presentación en carrito o historial.
  String get presentationLabelForDisplay {
    if (presentationDisplayName != null &&
        presentationDisplayName!.trim().isNotEmpty) {
      return presentationDisplayName!.trim();
    }
    return unitType.label;
  }

  /// Etiqueta de temperatura según modo configurable o legacy.
  String get temperatureLabelForDisplay => saleTemperatureLabelForDisplay(
    product: product,
    temperature: temperature,
  );

  /// Unidades físicas que afectan `stockUnits`.
  int get unitsToDeduct => cartLineUnitsToDeduct(this);

  /// Identidad para fusionar líneas iguales en el carrito.
  bool matchesCartLine({
    required String productId,
    required Temperature temp,
    UnitType? type,
    String? presentationId,
  }) {
    if (productId != product.id) return false;
    if (presentationId != null && presentationId.isNotEmpty) {
      return salePresentationId == presentationId && temperature == temp;
    }
    return unitType == type && temperature == temp;
  }
}
