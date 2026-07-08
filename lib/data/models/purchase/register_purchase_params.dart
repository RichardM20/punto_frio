import 'package:punto_frio_donde_angel/data/models/inventory/cart_product_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/weighted_average_pricing.dart';

/// Agregación de datos para registrar una compra/surtido en una sola llamada al servicio.
///
/// Evita listas largas de parámetros en [PurchaseFirestoreService.registerPurchase] y
/// documenta el contrato de entrada (carrito, auditoría y pago en uno o dos tramos).
class RegisterPurchaseParams {
  /// Crea el DTO con todos los campos requeridos por la persistencia transaccional.
  ///
  /// Parámetros:
  /// [items] - Líneas del carrito con `cost` y unidades de stock.
  /// [userId] / [userName] - Usuario que registra la compra.
  /// [paymentSplits] - 1 o 2 tramos; suma de `amountCop` debe ser el costo total del carrito.
  /// [applyWeightedRetailPricesByProductId] - Por `productId`: `false` hace que ese producto
  /// solo persista `cost_per_base_unit_cop` (promedio), no `sale_presentations`. Ausente → `true`.
  /// [weightedMinCostPerBoxDeltaCopForRetailPrices] - Umbral fase C; `0` recalcula precios ante cualquier cambio de caja.
  const RegisterPurchaseParams({
    required this.items,
    required this.paymentSplits,
    required this.supplierId,
    required this.supplierName,
    this.applyWeightedRetailPricesByProductId = const {},
    this.weightedMinCostPerBoxDeltaCopForRetailPrices =
        kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices,
    this.shiftId,
  });

  final List<CartItemModel> items;

  /// Proveedor asociado a la compra (obligatorio en altas nuevas).
  final String supplierId;

  /// Nombre denormalizado del proveedor en el documento de compra.
  final String supplierName;

  /// Tramos desde los que se debita el costo; saldo validado por cuenta en el servicio.
  final List<PaymentSplit> paymentSplits;

  /// Preferencias por producto del carrito agregado; ver constructor.
  final Map<String, bool> applyWeightedRetailPricesByProductId;

  /// Mínimo |Δ costo referencia| en COP para recalcular `sale_presentations` (además del flag por producto).
  final int weightedMinCostPerBoxDeltaCopForRetailPrices;

  /// Turno de caja abierto al registrar la compra.
  final String? shiftId;

  /// Si se recalculan precios de venta para [productId] en esta compra.
  bool applyWeightedRetailPricesFor(String productId) =>
      applyWeightedRetailPricesByProductId[productId] ?? true;
}

/// Resultado de [PurchaseFirestoreService.registerPurchase] para feedback en UI.
///
/// [recalculatedPriceProductNames] — productos donde se **recalcularon** precios de venta.
/// [updatedWeightedCostOnlyProductNames] — costo base actualizado pero **sin** tocar
/// `sale_presentations` (umbral COP o el flag de ese `productId` en `false`).
class RegisterPurchaseResult {
  /// Crea el resultado post-compra.
  const RegisterPurchaseResult({
    this.recalculatedPriceProductNames = const [],
    this.updatedWeightedCostOnlyProductNames = const [],
  });

  /// Nombres con `sale_presentations` regeneradas (márgenes × nuevo costo).
  final List<String> recalculatedPriceProductNames;

  /// Nombres con solo `cost_per_base_unit_cop` persistido por promedio.
  final List<String> updatedWeightedCostOnlyProductNames;
}
