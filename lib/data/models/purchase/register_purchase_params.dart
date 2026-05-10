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
  /// [applyWeightedRetailPrices] - Si es `false`, el promedio solo actualiza `costPerBoxCOP`, no `prices`.
  /// [weightedMinCostPerBoxDeltaCopForRetailPrices] - Umbral fase C; `0` recalcula precios ante cualquier cambio de caja.
  const RegisterPurchaseParams({
    required this.items,
    required this.paymentSplits,
    this.applyWeightedRetailPrices = true,
    this.weightedMinCostPerBoxDeltaCopForRetailPrices =
        kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices,
  });

  final List<CartItemModel> items;

  /// Tramos desde los que se debita el costo; saldo validado por cuenta en el servicio.
  final List<PaymentSplit> paymentSplits;

  /// Si es `false`, no se escribe el mapa `prices` aunque cambie el costo promedio.
  final bool applyWeightedRetailPrices;

  /// Mínimo |Δ costo por caja| en COP para recalcular `prices` (además de [applyWeightedRetailPrices]).
  final int weightedMinCostPerBoxDeltaCopForRetailPrices;
}

/// Resultado de [PurchaseFirestoreService.registerPurchase] para feedback en UI.
///
/// [recalculatedPriceProductNames] — productos donde se **recalcularon** precios de venta.
/// [updatedWeightedCostOnlyProductNames] — costo por caja actualizado pero **sin** tocar `prices`
/// (umbral COP o [RegisterPurchaseParams.applyWeightedRetailPrices] en `false`).
class RegisterPurchaseResult {
  /// Crea el resultado post-compra.
  const RegisterPurchaseResult({
    this.recalculatedPriceProductNames = const [],
    this.updatedWeightedCostOnlyProductNames = const [],
  });

  /// Nombres con `prices` regenerados (márgenes × nuevo costo).
  final List<String> recalculatedPriceProductNames;

  /// Nombres con solo `costPerBoxCOP` persistido por promedio.
  final List<String> updatedWeightedCostOnlyProductNames;
}
