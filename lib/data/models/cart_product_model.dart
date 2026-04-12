import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Modelo de línea de carrito para ventas o compras.
///
/// Encapsula la configuración de presentación/temperatura y la cantidad para
/// poder calcular subtotal y movimiento real de inventario en `stockUnits`.
class CartItemModel {
  final ProductModel product;
  UnitType unitType;
  Temperature temperature;
  int quantity;
  int? cost; // Nuevo campo para el costo de compra
  String paymentMethod; // metodo de pago (cash, bank, etc.)
  String financialAccountId; // id de la cuenta financiera
  String financialAccountName; // nombre de la cuenta financiera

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
  });

  /// Retorna la llave de precio usada en el mapa de precios del producto.
  ///
  /// Ejemplo: `unit_fria`, `sixpack_clima`.
  String get priceKey => '${unitType.value}_${temperature.value}';

  /// Calcula el subtotal de la línea multiplicando precio por cantidad.
  int get subtotal {
    final price = product.prices[priceKey] ?? 0;
    return price * quantity;
  }

  /// Calcula las unidades físicas que afectan `stockUnits`.
  ///
  /// Este valor es clave para deducción en ventas y adición en compras,
  /// considerando multiplicadores de presentación (1, 6 o 24).
  int get unitsToDeduct {
    // Usamos el multiplicador de tu Enum (1, 6 o 24)
    return quantity * unitType.multiplier;
  }
}
