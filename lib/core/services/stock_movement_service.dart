import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

/// Servicio de dominio para centralizar reglas de movimiento de inventario.
///
/// Todas las operaciones se expresan en unidades físicas (`stockUnits`).
class StockMovementService {
  /// Valida que los ítems del carrito tengan cantidades y datos válidos.
  ///
  /// Verifica que la lista de items no esté vacía y que cada item
  /// tenga una cantidad positiva y un producto con ID válido.
  ///
  /// [items] - Lista de items del carrito a validar
  ///
  /// Lanza [ValidationFailure] si:
  /// - La lista de items está vacía
  /// - Algún item tiene cantidad <= 0
  /// - Algún producto no tiene ID válido
  ///
  /// Ejemplo:
  /// ```dart
  /// final items = [CartItemModel(product: product, quantity: 2)];
  /// validateItems(items); // OK
  /// validateItems([]); // Lanza ValidationFailure
  /// ```
  void validateItems(List<CartItemModel> items) {
    if (items.isEmpty) {
      throw const ValidationFailure('No hay items para procesar');
    }

    for (final item in items) {
      if (item.quantity <= 0) {
        throw const ValidationFailure('La cantidad debe ser mayor que cero');
      }
      if (item.product.id.isEmpty) {
        throw const ValidationFailure(
          'Hay un producto sin identificador válido',
        );
      }
    }
  }

  /// Resume el movimiento total de inventario por producto.
  ///
  /// Recorre cada item del carrito y toma `unitsToDeduct` (ya convertido a
  /// unidades físicas: unidad=1, sixpack=6, caja=[ProductModel.unitsPerBox]).
  /// Si un producto aparece varias veces, acumula sus unidades en una sola
  /// entrada del mapa para evitar actualizaciones duplicadas de `stockUnits`.
  ///
  /// Retorna un `Map<productId, totalUnidades>`.
  ///
  /// Ejemplo:
  /// - A: 2 sixpack (12) + 3 unidad (3) => A: 15
  /// - B: 1 caja (p. ej. 24 u. si el producto trae 24 por caja) => B: 24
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

  /// Agrupa unidades de ingreso y costo COP por producto para **una compra**.
  ///
  /// Suma [CartItemModel.unitsToDeduct] y `cost ?? 0` por [CartItemModel.product.id].
  /// Varias líneas del mismo SKU se fusionan **antes** del promedio ponderado al
  /// registrar la compra en el servicio Firestore de compras.
  ///
  /// Retorna: `productId → (totalUnits, totalLineCostCop)`.
  Map<String, ({int totalUnits, int totalLineCostCop})>
  aggregatePurchaseLineTotalsByProduct(List<CartItemModel> items) {
    final out = <String, ({int totalUnits, int totalLineCostCop})>{};
    for (final item in items) {
      final id = item.product.id;
      final u = item.unitsToDeduct;
      final c = item.cost ?? 0;
      final prev = out[id];
      if (prev == null) {
        out[id] = (totalUnits: u, totalLineCostCop: c);
      } else {
        out[id] = (
          totalUnits: prev.totalUnits + u,
          totalLineCostCop: prev.totalLineCostCop + c,
        );
      }
    }
    return out;
  }

  /// Verifica que haya suficiente stock disponible antes de confirmar una venta.
  ///
  /// Compara el stock actual de cada producto con las unidades requeridas
  /// para la operación. Si algún producto no tiene stock suficiente,
  /// lanza una excepción para prevenir la venta.
  ///
  /// [currentStockByProduct] - Mapa con stock actual por producto (productId -> stockUnits)
  /// [requiredUnitsByProduct] - Mapa con unidades requeridas por producto (productId -> unidades)
  ///
  /// Lanza [StockFailure] si:
  /// - Cualquier producto tiene stock insuficiente
  /// - Se intenta vender más unidades de las disponibles
  ///
  /// Ejemplo:
  /// ```dart
  /// final currentStock = {'prod1': 10, 'prod2': 5};
  /// final required = {'prod1': 3, 'prod2': 7}; // prod2 insuficiente
  /// ensureEnoughStock(currentStock, required); // Lanza StockFailure
  /// ```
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

  /// Construye un preview del inventario después de aplicar las líneas de deuda.
  ///
  /// Recorre cada línea de deuda y construye un preview del inventario para cada producto.
  ///
  /// [lines] - Lista de líneas de deuda a procesar
  ///
  /// Retorna una lista de [ProductStockPreview] con el nombre del producto, el stock actual y el stock proyectado.
  ///
  /// Ejemplo:
  /// ```dart
  /// final lines = [CreateDebtLineInput(product: product, unitsToDeduct: 10)];
  /// final preview = buildStockPreview(lines); // [ProductStockPreview(productName: 'Producto 1', currentStockUnits: 100, unitsToDeduct: 10)]
  /// ```
  List<ProductStockPreview> buildStockPreview(List<CreateDebtLineInput> lines) {
    final byProduct = <String, ProductStockPreview>{};
    for (final line in lines) {
      final productId = line.product.id;
      final previous = byProduct[productId];
      if (previous == null) {
        byProduct[productId] = ProductStockPreview(
          productName: line.product.name,
          currentStockUnits: line.product.stockUnits,
          unitsToDeduct: line.unitsToDeduct,
        );
      } else {
        byProduct[productId] = ProductStockPreview(
          productName: previous.productName,
          currentStockUnits: previous.currentStockUnits,
          unitsToDeduct: previous.unitsToDeduct + line.unitsToDeduct,
        );
      }
    }
    return byProduct.values.toList();
  }
}
