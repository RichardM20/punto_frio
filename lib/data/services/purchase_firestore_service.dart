import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';

import '../models/models.dart';
import 'firebase_service.dart';

/// Registro de compras/surtido: stock, documento de compra y egreso de caja/banco.
///
/// Escribe en [collectionNamePurchases], detalles bajo la misma subcolección de detalle
/// que ventas ([collectionNameSalesDetail]), incrementa `stockUnits` en [collectionNameProduct]
/// y descuenta el costo total de [collectionNameFinancialAccounts] en una **transacción**.
class PurchaseFirestoreService {
  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Inyecta Firestore y reglas de movimiento de stock.
  ///
  /// Parámetros:
  /// [firebaseService] - Firestore y ejecución transaccional.
  /// [stockMovementService] - Validación previa de ítems del carrito.
  PurchaseFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  /// Registra la compra, suma stock y debita el costo total de la cuenta origen.
  ///
  /// **Costo total:** suma de `(item.cost ?? 0)` por cada línea en [params.items] (`total_cost` en el doc raíz).
  ///
  /// Flujo transaccional:
  /// 1. [StockMovementService.validateItems] sobre [RegisterPurchaseParams.items].
  /// 2. Calcula [totalCost] y exige [RegisterPurchaseParams.financialAccountId] no vacío (tras trim).
  /// 3. **Lee** la cuenta: existe, `is_active == true`, y `current_balance >= totalCost`
  ///    (si no, no se registra compra ni stock).
  /// 4. **Escribe** documento de compra, detalle por ítem (`units_added` = unidades físicas),
  ///    [FieldValue.increment] positivo en cada producto, y decremento de `totalCost` en la cuenta
  ///    con `updated_at`.
  ///
  /// Parámetros:
  /// [params] - [RegisterPurchaseParams] con carrito, auditoría y datos de pago/cuenta.
  ///
  /// Retorna: [Future] al confirmar la transacción.
  ///
  /// Lanza [ValidationFailure] si:
  /// - Carrito inválido; id de cuenta vacío; cuenta inexistente o inactiva; saldo insuficiente.
  ///
  /// Lanza [AppFailure] vía [FailureMapper] si falla `update` de producto inexistente, red o permisos.
  ///
  /// Ejemplo:
  /// ```dart
  /// await purchaseFirestoreService.registerPurchase(
  ///   RegisterPurchaseParams(
  ///     items: cartItems,
  ///     userId: uid,
  ///     userName: displayName,
  ///     paymentMethod: AccountType.cash.value,
  ///     paymentMethodLabel: AccountType.cash.displayName,
  ///     financialAccountId: accountDocId,
  ///     financialAccountLabel: 'Caja principal',
  ///   ),
  /// );
  /// ```
  Future<void> registerPurchase(RegisterPurchaseParams params) async {
    try {
      final items = params.items;
      _stockMovementService.validateItems(items);

      final totalCost = items.fold<int>(
        0,
        (acc, item) => acc + (item.cost ?? 0),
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
          throw const ValidationFailure(
            'La cuenta financiera no está activa.',
          );
        }
        final balance = (accData['current_balance'] as num?)?.toInt() ?? 0;
        if (balance < totalCost) {
          throw const ValidationFailure(
            'Saldo insuficiente en la cuenta para esta compra.',
          );
        }

        final purchaseRef = fs.collection(collectionNamePurchases).doc();
        transaction.set(purchaseRef, {
          'user_id': params.userId,
          'user_name': params.userName,
          'total_cost': totalCost,
          'payment_method': params.paymentMethod,
          'payment_method_label': params.paymentMethodLabel,
          'financial_account_id': trimmedAccountId,
          'financial_account_name': params.financialAccountLabel,
          'date': FieldValue.serverTimestamp(),
          'items_count': items.length,
          'description': items
              .map((e) => '${e.quantity}x ${e.product.name}')
              .join(', '),
        });

        for (final item in items) {
          final detailRef = purchaseRef
              .collection(collectionNameSalesDetail)
              .doc();
          final productRef = fs.collection(collectionNameProduct).doc(
            item.product.id,
          );

          transaction.set(detailRef, {
            'id': detailRef.id,
            'product_id': item.product.id,
            'product_name': item.product.name,
            'quantity': item.quantity,
            'unit_type': item.unitType.value,
            'temperature': item.temperature.value,
            'subtotal': item.subtotal,
            'units_added': item.unitsToDeduct,
          });

          transaction.update(productRef, {
            'stockUnits': FieldValue.increment(item.unitsToDeduct),
          });
        }

        transaction.update(accountRef, {
          'current_balance': FieldValue.increment(-totalCost),
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Obtiene compras registradas en [collectionNamePurchases].
  ///
  /// Parámetros:
  /// [onDate] - Si es **null**, devuelve **todas** las compras ordenadas por `date`
  /// descendente (más recientes primero). Si está definido, filtra al **día calendario**
  /// en hora local (`[onDate]` año/mes/día, desde 00:00 hasta antes del día siguiente).
  ///
  /// Retorna: Lista de mapas con campos del documento más `'id'` (id del doc). Los
  /// timestamps `date` llegan como [Timestamp] de Firestore.
  ///
  /// Lanza [AppFailure] mapeado si falla la consulta (red, permisos, índice faltante).
  ///
  /// Nota: El filtro por día puede requerir índice compuesto `date` + `orderBy` en consola Firebase.
  Future<List<Map<String, dynamic>>> getPurchases({DateTime? onDate}) async {
    try {
      final col = _firebaseService.firestore.collection(collectionNamePurchases);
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

  /// Lee todos los documentos de la subcolección de detalle de una compra.
  ///
  /// Parámetros:
  /// [purchaseId] - Id del documento padre en [collectionNamePurchases].
  ///
  /// Retorna: Lista de mapas listos para [PurchaseDetailModel.fromFirestore].
  ///
  /// Lanza [AppFailure] mapeado si falla la lectura (red, permisos).
  Future<List<Map<String, dynamic>>> getPurchaseDetails(String purchaseId) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNamePurchases)
          .doc(purchaseId)
          .collection(collectionNameSalesDetail)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
