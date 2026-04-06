import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Servicio de dominio para centralizar reglas de movimiento de inventario.
///
/// Todas las operaciones se expresan en unidades físicas (`stockUnits`).
class StockMovementService {
  /// Valida que los ítems del carrito tengan cantidades válidas.
  void validateItems(List<CartItemModel> items) {
    if (items.isEmpty) {
      throw const ValidationFailure('No hay items para procesar');
    }

    for (final item in items) {
      if (item.quantity <= 0) {
        throw const ValidationFailure('La cantidad debe ser mayor que cero');
      }
      if (item.product.id.isEmpty) {
        throw const ValidationFailure('Hay un producto sin identificador válido');
      }
    }
  }

  /// Resume el movimiento total de inventario por producto.
  ///
  /// Recorre cada item del carrito y toma `unitsToDeduct` (ya convertido a
  /// unidades físicas con su multiplicador: unidad=1, sixpack=6, caja=24).
  /// Si un producto aparece varias veces, acumula sus unidades en una sola
  /// entrada del mapa para evitar actualizaciones duplicadas de `stockUnits`.
  ///
  /// Retorna un `Map<productId, totalUnidades>`.
  ///
  /// Ejemplo:
  /// - A: 2 sixpack (12) + 3 unidad (3) => A: 15
  /// - B: 1 caja (24) => B: 24
  Map<String, int> aggregateUnitsByProduct(List<CartItemModel> items) {
    final unitsByProduct = <String, int>{};
    for (final item in items) {
      unitsByProduct.update(
        item.product.id,
        (current) => current + item.unitsToDeduct,
        ifAbsent: () => item.unitsToDeduct,
      );
    }
    return unitsByProduct;
  }

  /// Verifica stock disponible antes de confirmar una venta.
  void ensureEnoughStock({
    required Map<String, int> currentStockByProduct,
    required Map<String, int> requiredUnitsByProduct,
  }) {
    for (final entry in requiredUnitsByProduct.entries) {
      final currentStock = currentStockByProduct[entry.key] ?? 0;
      if (currentStock < entry.value) {
        throw const StockFailure('Stock insuficiente para uno o más productos');
      }
    }
  }
}
