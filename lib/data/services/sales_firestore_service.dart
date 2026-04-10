import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../models/models.dart';
import 'firebase_service.dart';

/// Persistencia y consultas de ventas en Firestore.
///
/// Responsable de escribir documentos en [collectionNameSales], detalles en la
/// subcolección [collectionNameSalesDetail], actualizar [collectionNameProduct]
/// (`stockUnits`) y acreditar cobros en [collectionNameFinancialAccounts], de
/// forma **atómica** mediante transacción.
class SalesFirestoreService {
  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Inyecta dependencias de infraestructura y reglas de stock.
  ///
  /// Parámetros:
  /// [firebaseService] - Acceso a Firestore y [FirebaseService.runTransaction].
  /// [stockMovementService] - Validación de ítems, agregación de unidades y chequeo de stock.
  SalesFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  /// Registra una venta, descuenta inventario y acredita el cobro en la cuenta financiera.
  ///
  /// Flujo transaccional (una sola [Transaction]):
  /// 1. Valida [SaveSaleParams.items] con [StockMovementService.validateItems] y agrega unidades por producto.
  /// 2. Exige [SaveSaleParams.financialAccountId] no vacío (tras trim).
  /// 3. **Lee** la cuenta: debe existir y tener `is_active == true`.
  /// 4. **Lee** cada producto involucrado y comprueba stock con [StockMovementService.ensureEnoughStock].
  /// 5. **Escribe** documento de venta, un documento de detalle por línea, `stockUnits` con
  ///    [FieldValue.increment] negativo por ítem, y `current_balance` con incremento de [SaveSaleParams.total]
  ///    más `updated_at` en la cuenta.
  ///
  /// [SaveSaleParams.total] es el monto cobrado (tras descuento) que se suma al saldo de la cuenta.
  ///
  /// Parámetros:
  /// [params] - [SaveSaleParams] con carrito, montos, auditoría y pago/cuenta.
  ///
  /// Retorna: [Future] completado cuando la transacción confirma.
  ///
  /// Lanza [ValidationFailure] si:
  /// - Cuenta ausente, inactiva o id vacío; producto no encontrado.
  ///
  /// Lanza [StockFailure] si:
  /// - No hay suficiente `stockUnits` para algún producto.
  ///
  /// Lanza otros [AppFailure] vía [FailureMapper] por errores de red o permisos.
  ///
  /// Ejemplo:
  /// ```dart
  /// await salesFirestoreService.saveSale(
  ///   SaveSaleParams(
  ///     items: cart,
  ///     subtotalBeforeDiscount: 100000,
  ///     discountAmount: 5000,
  ///     total: 95000,
  ///     userId: uid,
  ///     userName: name,
  ///     paymentMethod: AccountType.cash.value,
  ///     paymentMethodLabel: AccountType.cash.displayName,
  ///     financialAccountId: accountId,
  ///     financialAccountName: 'Caja principal',
  ///   ),
  /// );
  /// ```
  Future<void> saveSale(SaveSaleParams params) async {
    try {
      final items = params.items;
      _stockMovementService.validateItems(items);
      final unitsByProduct = _stockMovementService.aggregateUnitsByProduct(
        items,
      );

      final trimmedAccountId = params.financialAccountId.trim();
      if (trimmedAccountId.isEmpty) {
        throw const ValidationFailure(
          'Selecciona una cuenta financiera válida.',
        );
      }

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;

        final accountRef = fs
            .collection(collectionNameFinancialAccounts)
            .doc(trimmedAccountId);
        final accountSnap = await transaction.get(accountRef);
        if (!accountSnap.exists) {
          throw const ValidationFailure('La cuenta financiera no existe.');
        }
        final accData = accountSnap.data()!;
        if (accData['is_active'] != true) {
          throw const ValidationFailure('La cuenta financiera no está activa.');
        }

        final currentStockByProduct = <String, int>{};
        for (final productId in unitsByProduct.keys) {
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(productId);
          final productSnap = await transaction.get(productRef);
          if (!productSnap.exists) {
            throw ValidationFailure('Producto no encontrado: $productId');
          }
          final pdata = productSnap.data()!;
          currentStockByProduct[productId] =
              (pdata['stockUnits'] as num?)?.toInt() ?? 0;
        }
        _stockMovementService.ensureEnoughStock(
          currentStockByProduct: currentStockByProduct,
          requiredUnitsByProduct: unitsByProduct,
        );

        final saleRef = fs.collection(collectionNameSales).doc();
        transaction.set(saleRef, {
          'id': saleRef.id,
          'user_id': params.userId,
          'user_name': params.userName,
          'subtotal_before_discount': params.subtotalBeforeDiscount,
          'discount_amount': params.discountAmount,
          'total': params.total,
          'payment_method': params.paymentMethod,
          'payment_method_label': params.paymentMethodLabel,
          'financial_account_id': trimmedAccountId,
          'financial_account_name': params.financialAccountName,
          'date': FieldValue.serverTimestamp(),
          'items_count': items.length,
          'description': items
              .map((e) => '${e.quantity}x ${e.product.name}')
              .join(', '),
        });

        for (final item in items) {
          final detailRef = saleRef.collection(collectionNameSalesDetail).doc();
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(item.product.id);

          transaction.set(detailRef, {
            'id': detailRef.id,
            'product_id': item.product.id,
            'product_name': item.product.name,
            'quantity': item.quantity,
            'unit_type': item.unitType.value,
            'temperature': item.temperature.value,
            'subtotal': item.subtotal,
            'units_deducted': item.unitsToDeduct,
          });

          transaction.update(productRef, {
            'stockUnits': FieldValue.increment(-item.unitsToDeduct),
          });
        }

        transaction.update(accountRef, {
          'current_balance': FieldValue.increment(params.total),
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Ventas ordenadas por `date` descendente; mismo criterio que [PurchaseFirestoreService.getPurchases].
  ///
  /// Parámetros:
  /// [onDate] - Si es **null**, devuelve **todas** las ventas. Si está definido, filtra al **día
  /// calendario** local (desde 00:00 hasta antes del día siguiente).
  ///
  /// Retorna: Lista de mapas con campos del documento más `'id'`. Los timestamps `date` llegan
  /// como [Timestamp] de Firestore.
  ///
  /// Lanza [AppFailure] mapeado si falla la consulta.
  ///
  /// Nota: El filtro por día puede requerir índice compuesto `date` + `orderBy` en consola Firebase.
  Future<List<Map<String, dynamic>>> getSales({DateTime? onDate}) async {
    try {
      final col = _firebaseService.firestore.collection(collectionNameSales);
      late final QuerySnapshot<Map<String, dynamic>> snapshot;

      if (onDate == null) {
        snapshot = await col.orderBy('date', descending: true).get();
      } else {
        final start = DateTime(onDate.year, onDate.month, onDate.day);
        final end = start.add(const Duration(days: 1));
        snapshot = await col
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
            .where('date', isLessThan: Timestamp.fromDate(end))
            .orderBy('date', descending: true)
            .get();
      }

      return snapshot.docs.map((doc) {
        return <String, dynamic>{...doc.data(), 'id': doc.id};
      }).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lee todos los documentos de la subcolección de detalle de una venta.
  ///
  /// Parámetros:
  /// [saleId] - Id del documento padre en [collectionNameSales].
  ///
  /// Retorna: Lista de mapas (campos de cada línea: producto, cantidad, `units_deducted`, etc.).
  ///
  /// Lanza [AppFailure] mapeado si falla la lectura (red, permisos).
  Future<List<Map<String, dynamic>>> getSaleDetails(String saleId) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameSales)
          .doc(saleId)
          .collection(collectionNameSalesDetail)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
