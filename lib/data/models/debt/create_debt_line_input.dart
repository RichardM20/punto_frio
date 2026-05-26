import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';

/// Una línea de fiado antes de persistir en [collectionNameDebtLines].
///
/// Solo presentaciones de [ProductModel.salePresentations] (`unit_type`:
/// `sale_presentation` en Firestore).
class CreateDebtLineInput {
  /// Define producto configurable, presentación, cantidad y precio pactado (COP).
  CreateDebtLineInput({
    required this.product,
    required this.temperature,
    required this.salePresentationId,
    required this.presentationDisplayName,
    required this.presentationConversionFactor,
    required this.quantity,
    required this.unitPriceCop,
  }) : unitType = UnitType.unit;

  final ProductModel product;
  final Temperature temperature;
  final String salePresentationId;
  final String presentationDisplayName;
  final int presentationConversionFactor;
  final int quantity;
  final int unitPriceCop;

  /// Compatibilidad con agregadores que esperan [UnitType] en líneas configurables.
  final UnitType unitType;

  /// Unidades físicas a descontar de inventario (unidad base).
  int get unitsToDeduct => toCartItemForStockValidation().unitsToDeduct;

  /// Subtotal pactado de la línea (COP).
  int get lineTotalCop => toCartItemForStockValidation().subtotal;

  /// Ítem de carrito para validación de stock y liquidación como venta.
  CartItemModel toCartItemForStockValidation() {
    return CartItemModel(
      product: product,
      unitType: UnitType.unit,
      temperature: temperature,
      quantity: quantity,
      salePresentationId: salePresentationId,
      presentationDisplayName: presentationDisplayName,
      presentationConversionFactor: presentationConversionFactor,
      unitPriceCop: unitPriceCop,
    );
  }
}

/// Mapa Firestore de una línea de deuda (configurable).
Map<String, dynamic> createDebtLineFirestorePayload({
  required String lineId,
  required CreateDebtLineInput line,
  required int sortOrder,
}) {
  return {
    'id': lineId,
    'product_id': line.product.id,
    'product_name_snapshot': line.product.name,
    'unit_type': 'sale_presentation',
    'temperature': line.temperature.value,
    'quantity': line.quantity,
    'units_discounted': line.unitsToDeduct,
    'unit_price_cop': line.unitPriceCop,
    'line_total_cop': line.lineTotalCop,
    'sort_order': sortOrder,
    'sale_presentation_id': line.salePresentationId,
    'presentation_name': line.presentationDisplayName,
    'presentation_conversion_factor': line.presentationConversionFactor,
  };
}
